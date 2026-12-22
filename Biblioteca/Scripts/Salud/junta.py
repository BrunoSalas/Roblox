# junta.py salida ini1:fin1:toma1 ... : une tramos grabados con GO=ini (verde antes del inicio)
import sys,subprocess,numpy as np,os
def verde(f):
    raw=subprocess.run(['ffmpeg','-v','error','-i',f,'-t','4','-vf','fps=60,scale=32:18:flags=area','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
    m=np.frombuffer(raw,np.uint8).reshape(-1,18,32,3)[:,3:15,5:27].astype(int).reshape(-1,12*22,3).mean(1)
    v=np.where((m[:,1]>190)&(m[:,0]<70)&(m[:,2]<70))[0]; return (v[-1]+1)/60
out=sys.argv[1]; L=[]
for i,a in enumerate(sys.argv[2:]):
    s,e,f=a.split(':'); d=float(e)-float(s); t0=verde(f); n=round(float(e)*30)-round(float(s)*30); p=f'/tmp/tr{i}.mp4'; print(f,round(t0,3),n)
    subprocess.run(['ffmpeg','-y','-v','error','-ss',f'{t0+.02:.3f}','-i',f,'-vf','fps=30','-frames:v',str(n),'-an','-c:v','libx264','-preset','veryfast','-crf','12','-pix_fmt','yuv420p',p],check=True); L.append(p)
open('/tmp/l.txt','w').write(''.join(f"file '{p}'\n" for p in L)); subprocess.run(['ffmpeg','-y','-v','error','-f','concat','-safe','0','-i','/tmp/l.txt','-c','copy',out],check=True)
