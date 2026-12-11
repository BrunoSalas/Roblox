import subprocess, numpy as np, sys
W,H=96,54
src=sys.argv[1]
raw=subprocess.run(['ffmpeg','-v','error','-i',src,'-vf',f'scale={W}:{H},fps=30','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
f=np.frombuffer(raw,np.uint8).reshape(-1,H,W,3).astype(int)
c=f[:,20:34,40:56]
v=((c[...,1]>200)&(c[...,0]<60)&(c[...,2]<60)).mean((1,2))>0.8
idx=np.where(v)[0]; F0=idx[-1]+1
neg=(c.sum(3)<30).mean((1,2))>0.9
FN=F0+30+np.where(neg[F0+30:])[0][0]
print(F0,FN,(FN-F0)/30); open('marcas.txt','w').write(f'{F0} {FN}')
