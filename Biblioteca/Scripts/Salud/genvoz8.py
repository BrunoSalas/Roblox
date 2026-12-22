import json,os,sys,soundfile as sf
from voz import *; from lineas import *
D=json.load(open('durs.json')); os.makedirs('ep8/voces',exist_ok=True)
for i,l in enumerate(G[8]):
    v,p,s=VOZ[l[0]]; x,sr=k.create(l[-1],voice=v,speed=VEL8[l[0]],lang='es-419'); x=pitch(trim(x,sr),sr,p)
    sf.write(f'ep8/voces/{i+1:02}.wav',x,sr); D[f'8.{i+1}']=round(len(x)/sr,2); print(i+1,D[f'8.{i+1}'],l[0],l[1])
from voz import k
for i,t in((1,'¡Ah, achú!'),(28,'Ah. Aah. ¡Achú!'),(32,'¡Ah, achú!')):
    v,p,q=VOZ[G[8][i-1][0]]; x,sr=k.create(t,voice=v,speed=.95,lang='es-419'); x=pitch(trim(x,sr),sr,p*1.05); sf.write(f'ep8/voces/{i:02}.wav',x,sr); D[f'8.{i}']=round(len(x)/sr,2); print(i,D[f'8.{i}'])
json.dump(D,open('durs.json','w')); print(sum(D[f'8.{i+1}'] for i in range(len(G[8]))))
