import json,os,numpy as np,soundfile as sf
from voz import *; from lineas import *
D={}
for e,L in G.items():
    os.makedirs(f'ep{e}/voces',exist_ok=True)
    for i,l in enumerate(L):
        v,p,s=VOZ[l[0]]; x,sr=k.create(l[2] if len(l)>2 else l[1],voice=v,speed=s,lang='es-419'); x=pitch(trim(x,sr),sr,p)
        sf.write(f'ep{e}/voces/{i+1:02}.wav',x,sr); D[f'{e}.{i+1}']=round(len(x)/sr,2)
json.dump(D,open('durs.json','w'))
for e,L in G.items(): print(e,[(i+1,D[f'{e}.{i+1}'],l[1][:22]) for i,l in enumerate(L)],round(sum(D[f'{e}.{i+1}'] for i in range(len(L))),1))
