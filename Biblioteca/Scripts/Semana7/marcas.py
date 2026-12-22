# marcas.py toma.mp4 -> lista de (inicio, fin) en segundos de cada episodio (entre verde y negro)
import subprocess,numpy as np,sys,json
def marcas(f):
    r=subprocess.run(['ffprobe','-v','error','-select_streams','v','-show_entries','stream=width,height,r_frame_rate,nb_frames,avg_frame_rate','-show_entries','format=duration','-of','json',f],capture_output=True,text=True).stdout; j=json.loads(r); s=j['streams'][0]
    raw=subprocess.run(['ffmpeg','-v','error','-i',f,'-vf','fps=60,scale=32:18:flags=area','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
    a=np.frombuffer(raw,np.uint8).reshape(-1,18,32,3)[:,3:15,5:27].astype(int); m=a.reshape(len(a),-1,3).mean(1)
    v=(m[:,1]>190)&(m[:,0]<70)&(m[:,2]<70); n=(m.sum(1)<24)
    st=0;o=[];i0=None
    for i in range(len(m)):
        if v[i]: i0=i+1
        elif n[i] and i0 is not None: o.append((i0/60,i/60)); i0=None
    return s,j['format'],o
if __name__=='__main__': print(marcas(sys.argv[1]))
