import cv2,glob,numpy as np
from PIL import Image,ImageDraw,ImageFont
import subprocess
F=subprocess.run("fc-list | grep -i 'archivo.\\?black' | head -1 | cut -d: -f1",shell=True,capture_output=True,text=True).stdout.strip()
R='/tmp/claude-tool-results/*/mcp-remote-devices-blob-'
# ep: (id, lineas, zoom, centro x(0-1 en vertical), y arriba del recorte(0-1), y texto)
M={1:('1797965967501',['¡NO ME','GUSTA!'],1.0,.5,.0,45),2:('1797965964435',['¡PERDÓN,','MAMÁ!'],1.0,.5,.5,170),3:('1797965970483',['¿ME','PRESTAS?'],1.0,.5,.0,40),
4:('1797965973543',['¡NO LO','TOQUES!'],1.0,.5,.15,60),5:('1797965976523',['¡ERA','BROMA!'],1.0,.5,.62,110),6:('1797965602210',['¿CUÁNTO','DORMÍ?'],1.18,.56,.3,130),7:('1797965599491',['¡NO PUEDO','PARAR!'],1.0,.5,.35,150)}
for e,(i,tx,z,cx,cy,ty) in M.items():
    im=cv2.imread(glob.glob(R+i+'*')[0]); im=cv2.rotate(im,cv2.ROTATE_90_COUNTERCLOCKWISE); h,w=im.shape[:2]
    cw=w/z; ch=cw*16/9; x=min(max(cx*w-cw/2,0),w-cw); y=min(max(cy*(h-ch),0),h-ch)
    im=im[int(y):int(y+ch),int(x):int(x+cw)]; im=cv2.resize(im,(1080,1920),interpolation=cv2.INTER_LANCZOS4)
    b=cv2.GaussianBlur(im,(0,0),2.2); im=cv2.addWeighted(im,1.6,b,-.6,0)
    hs=cv2.cvtColor(im,cv2.COLOR_BGR2HSV); hs[...,1]=cv2.LUT(hs[...,1],np.clip(np.arange(256)*1.14,0,255).astype('uint8')); im=cv2.cvtColor(hs,cv2.COLOR_HSV2BGR)
    if e==7: im=cv2.LUT(im,(255*(np.arange(256)/255)**.78).astype('uint8'))
    P=Image.fromarray(im[...,::-1]); d=ImageDraw.Draw(P); y=ty
    for k,t in enumerate(tx):
        s=300
        while True:
            f=ImageFont.truetype(F,s); bb=d.textbbox((0,0),t,font=f,stroke_width=18)
            if bb[2]-bb[0]<=960: break
            s-=4
        s=min(s,215); f=ImageFont.truetype(F,s); bb=d.textbbox((0,0),t,font=f,stroke_width=18); xx=(1080-(bb[2]-bb[0]))/2-bb[0]
        d.text((xx+6,y-bb[1]+10),t,font=f,fill='black',stroke_width=22,stroke_fill='black')
        d.text((xx,y-bb[1]),t,font=f,fill=(255,215,40) if k else 'white',stroke_width=18,stroke_fill='black'); y+=bb[3]-bb[1]-8
    P.save(f'ep{e}/miniatura.jpg',quality=92)
ims=[cv2.resize(cv2.imread(f'ep{e}/miniatura.jpg'),(270,480),interpolation=cv2.INTER_AREA) for e in M]; cv2.imwrite('minis.jpg',np.hstack(ims))
