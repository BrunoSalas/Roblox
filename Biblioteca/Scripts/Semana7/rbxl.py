# Lector/escritor mínimo de .rbxl binario: conserva todos los bloques y permite agregar scripts
import struct,lz4.block,zstandard
def rd(path):
    b=open(path,'rb').read(); p=32; ch=[]
    nc,ni=struct.unpack('<ii',b[16:24])
    while p<len(b):
        n=b[p:p+4]; c,u,_=struct.unpack('<III',b[p+4:p+16]); d=b[p+16:p+16+(c or u)]; raw=b[p:p+16+(c or u)]; p+=16+(c or u)
        if c: d=zstandard.ZstdDecompressor().decompress(d,max_output_size=u) if d[:4]==b'\x28\xb5\x2f\xfd' else lz4.block.decompress(d,uncompressed_size=u)
        ch.append([n,d,raw])
        if n==b'END\0': break
    return b[:32],nc,ni,ch
def s(d,p): n,=struct.unpack('<I',d[p:p+4]); return d[p+4:p+4+n],p+4+n
def unint(d,p,n,w=4):
    return [int.from_bytes(bytes(d[p+k*n+i] for k in range(w)),'big') for i in range(n)]
def inter(v,w=4): return b''.join(bytes((x>>(8*(w-1-k)))&255 for x in v) for k in range(w))
zz=lambda x:(x>>1)^-(x&1)
ez=lambda x:((x<<1)^(x>>31))&0xffffffff
def refs(d,p,n):
    a=0;o=[]
    for x in unint(d,p,n): a+=zz(x);o.append(a)
    return o
def erefs(v):
    o=[];a=0
    for x in v:o.append(ez(x-a));a=x
    return inter(o)
class Place:
    def __init__(S,path):
        S.head,S.nc,S.ni,S.ch=rd(path); S.cls={}; S.name={}; S.parent={}; S.klass={}
        for n,d,_ in S.ch:
            if n==b'INST':
                t,=struct.unpack('<I',d[:4]); cn,p=s(d,4); sv=d[p]; k,=struct.unpack('<I',d[p+1:p+5]); r=refs(d,p+5,k); S.cls[t]=(cn.decode(),r,sv)
                for x in r:S.klass[x]=cn.decode()
            elif n==b'PROP':
                t,=struct.unpack('<I',d[:4]); pn,p=s(d,4)
                if pn==b'Name' and d[p]==1:
                    p+=1
                    for x in S.cls[t][1]: v,p=s(d,p); S.name[x]=v.decode('utf8','replace')
            elif n==b'PRNT':
                k,=struct.unpack('<I',d[1:5]); a=refs(d,5,k); b=refs(d,5+4*k,k); S.parent=dict(zip(a,b)); S.order=a
    def props(S,cn):
        o={}
        for n,d,_ in S.ch:
            if n==b'PROP':
                t,=struct.unpack('<I',d[:4])
                if S.cls[t][0]==cn: pn,p=s(d,4); o[pn.decode()]=(S.cls[t][1],d[p],d[p+1:])
        return o
    def path(S,x):
        o=[]
        while x!=-1 and x in S.name: o.append(S.name[x]); x=S.parent.get(x,-1)
        return '.'.join(reversed(o))
    def find(S,path): 
        for x in S.name:
            if S.path(x)==path: return x
