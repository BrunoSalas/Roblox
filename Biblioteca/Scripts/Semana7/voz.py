# voz.py guion.json outdir : genera voces kokoro por línea
import sys,json,os,numpy as np,soundfile as sf
from kokoro_onnx import Kokoro
k=Kokoro('/root/w/kokoro-v1.0.onnx','/root/w/voices-v1.0.bin')
def trim(x,sr):
    a=np.abs(x);i=np.where(a>0.012*a.max())[0];return x[max(0,i[0]-int(.02*sr)):i[-1]+int(.05*sr)]
def pitch(x,sr,f):  # f>1 mas agudo, mantiene duracion
    if f==1: return x
    import subprocess
    sf.write('/tmp/a.wav',x,sr);subprocess.run(['ffmpeg','-y','-v','error','-i','/tmp/a.wav','-af',f'asetrate={int(sr*f)},aresample={sr},atempo={1/f:.4f}','/tmp/b.wav'],check=True);return sf.read('/tmp/b.wav')[0]
if __name__=='__main__':
    V={'Max':('em_alex',1.0,1.12),'Leo':('em_santa',1.08,1.12),'F':('ef_dora',1.0,1.1)}
    os.makedirs('/root/w/t',exist_ok=True)
    for n,(v,p,s) in V.items():
        x,sr=k.create('¡Que no me gusta! Aquí, si niegas que te gusta alguien, tus pies te llevan con esa persona.',voice=v,speed=s,lang='es-419')
        x=pitch(trim(x,sr),sr,p);sf.write(f'/root/w/t/{n}.wav',x,sr);print(n,len(x)/sr,sr)
