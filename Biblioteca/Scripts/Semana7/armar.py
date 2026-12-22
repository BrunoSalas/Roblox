# armar.py base.rbxl salida.rbxl Ruta/Script.lua:Clase:Padre ... -> agrega scripts sin tocar lo demás
import sys,struct; sys.path.insert(0,'/root/w'); from rbxl import *
def chunk(n,d): return n+struct.pack('<III',0,len(d),0)+d
def S_(x): x=x if isinstance(x,bytes) else x.encode(); return struct.pack('<I',len(x))+x
def armar(base,out,scripts,folder='Semana7'):
    # scripts: (nombre, clase, padre 'RS'|'SPS', fuente)
    P=Place(base); mx=max(P.klass); T=max(P.cls)+1
    svc={P.klass[x]:x for x,b in P.parent.items() if b==-1}
    svc['StarterPlayerScripts']=next(x for x in P.klass if P.klass[x]=='StarterPlayerScripts')
    new=[]; par=[]; ins=[]; pr=[]
    fid=mx+1; mx+=1
    ins.append((T,'Folder',[fid])); pr.append((T,'Name',b'\x01'+S_(folder))); new.append(fid); par.append(svc['ReplicatedStorage']); T+=1
    for cn in('ModuleScript','LocalScript'):
        L=[x for x in scripts if x[1]==cn]
        if not L: continue
        ids=[mx+1+i for i in range(len(L))]; mx+=len(L)
        ins.append((T,cn,ids)); pr.append((T,'Name',b'\x01'+b''.join(S_(x[0]) for x in L))); pr.append((T,'Source',b'\x01'+b''.join(S_(x[3]) for x in L)))
        T+=1
        for i,x in zip(ids,L): new.append(i); par.append(fid if x[2]=='RS' else svc['StarterPlayerScripts'])
    o=[]; done=False
    for n,d,raw in P.ch:
        if n==b'PROP' and not done:
            for t,cn,ids in ins: o.append(chunk(b'INST',struct.pack('<I',t)+S_(cn)+b'\0'+struct.pack('<I',len(ids))+erefs(ids)))
            done=True
        if n==b'PRNT':
            for t,pn,v in pr: o.append(chunk(b'PROP',struct.pack('<I',t)+S_(pn)+v))
            a=P.order+new; b=[P.parent[x] for x in P.order]+par
            o.append(chunk(b'PRNT',b'\0'+struct.pack('<I',len(a))+erefs(a)+erefs(b))); continue
        o.append(raw)
    h=bytearray(P.head); h[16:24]=struct.pack('<ii',P.nc+len(ins),P.ni+len(new))
    open(out,'wb').write(bytes(h)+b''.join(o)); return Place(out)
if __name__=='__main__':
    import os; os.makedirs('/mnt/user-data/outputs',exist_ok=True)
    Q=armar('/mnt/user-data/uploads/Roblox/Biblioteca/CiudadMax_Final_ConMax.rbxl','/mnt/user-data/outputs/Semana7.rbxl',[('Prueba','ModuleScript','RS','return "ñandú ok"'),('Rod','LocalScript','SPS','print("hola")')])
    for x in Q.name:
        if Q.name[x] in('Prueba','Rod','Semana7'): print(Q.path(x),Q.klass[x])
