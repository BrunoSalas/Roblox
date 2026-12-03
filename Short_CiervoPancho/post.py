# post.py — edición de "Max y el ciervo que no se va" (Windows, ffmpeg de imageio-ffmpeg)
# uso: python post.py "tomas/<toma>.mkv"   -> final/short_final.mp4 + subtítulos
import subprocess, sys, re, os, numpy as np, imageio_ffmpeg
FF=imageio_ffmpeg.get_ffmpeg_exe()
SRC=sys.argv[1]; OUT='final'; os.makedirs(OUT,exist_ok=True)
DUR=41.9; FPS=30
SRC_DUR=38.55  # la toma empieza a fundirse a negro en 38.6: se congela el último cuadro para el llamado final
info=subprocess.run([FF,'-i',SRC],capture_output=True,text=True,errors='ignore').stderr
W,H=map(int,re.search(r'Video:.*?(\d{3,5})x(\d{3,5})',info).groups())
small=subprocess.run([FF,'-v','error','-i',SRC,'-vf','fps=30,scale=96:54','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
fr=np.frombuffer(small,np.uint8).reshape(-1,54,96,3).astype(int)
c=fr[:,12:26,40:56]   # zona de la vista 3D (arriba-centro de la ventana)
green=((c[...,1]>200)&(c[...,0]<60)&(c[...,2]<60)).mean((1,2))>0.8
gi=np.where(green)[0]; F0=gi[-1]+1
print('W,H',W,H,'verde',gi[0],gi[-1],'F0',F0)
# vista: bbox del verde a resolución completa
full=subprocess.run([FF,'-v','error','-ss',str((gi[-1]-2)/FPS),'-i',SRC,'-frames:v','1','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
g=np.frombuffer(full,np.uint8).reshape(H,W,3).astype(int)
m=(g[...,1]>200)&(g[...,0]<70)&(g[...,2]<70)
ys,xs=np.where(m); x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max()
vh=y1-y0+1; vw=x1-x0+1
CH=vh-8; CW=int(round(CH/0.5625)); CW=min(CW,vw); CW-=CW%2; CH-=CH%2
CX=x0+(vw-CW)//2; CY=y0+4
print('vista',x0,y0,vw,vh,'recorte',CX,CY,CW,CH)
# ---------- subtítulos (ASS 1080x1920) ----------
def ts(t): return '%d:%02d:%05.2f'%(int(t//3600),int(t%3600//60),t%60)
SUB=[(2.3,4.1,"...This isn't a dream, is it?"),
     (7.7,9.3,"I lost him. I'm a genius."),
     (10.0,11.35,"...Ok, I'm not a genius."),
     (12.3,14.4,"Look: you stay on your side of the forest..."),
     (14.4,16.6,"...and I stay on mine. Deal?"),
     (17.9,19.45,"...That was my only map."),
     (23.3,25.45,"Well... it was a pleasure, deer."),
     (28.6,30.7,"Were you protecting me this whole time?"),
     (32.0,33.45,"I'm gonna call you Pancho."),
     (35.0,36.3,"...Or whatever you want.")]
TOP=[(0.15,2.2,"NIGHT 1 OF 99"),(30.8,32.0,"NIGHT 2 OF 99")]
ASK=(36.4,39.3,"Is Pancho a friend\\Nor a foe?")
CTA=(39.3,DUR,"SUBSCRIBE\\NFOR MORE!")   # voz: "¡Suscríbete para ver más!" (v10, 39.45)
ass="""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Arial Black,84,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,6,2,2,90,170,560,1
Style: Top,Arial Black,110,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,8,3,8,70,70,260,1
Style: Cta,Arial Black,130,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,4,5,70,70,0,1
Style: Ask,Arial Black,100,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,7,3,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a,b,tx in TOP: ass+="Dialogue: 0,%s,%s,Top,,0,0,0,,{\\fad(80,250)}%s\n"%(ts(a),ts(b),tx)
for a,b,tx in SUB: ass+="Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n"%(ts(a),ts(b),tx)
ass+="Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(250,0)}%s\n"%(ts(ASK[0]),ts(ASK[1]),ASK[2])
ass+="Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n"%(ts(CTA[0]),ts(CTA[1]),CTA[2])
open(f'{OUT}/subtitulos_en.ass','w',encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d'%(int(t//3600),int(t%3600//60),int(t%60),int(round((t%1)*1000))%1000)
items=sorted(TOP+SUB+[(a,b,tx.replace('\\N',' ')) for a,b,tx in (ASK,CTA)])
srt=''.join(f"{i+1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i,(a,b,tx) in enumerate(items))
open(f'{OUT}/subtitulos_en.srt','w',encoding='utf-8').write(srt)
# ---------- render ----------
t0=F0/FPS
vf=f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,fps=30,tpad=stop_mode=clone:stop_duration={DUR-SRC_DUR:.2f},subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR-0.6}:d=0.6"
cmd=[FF,'-y','-v','error','-ss',f'{t0:.4f}','-t',str(SRC_DUR),'-i',SRC,'-i','audio/mezcla.wav','-map','0:v','-map','1:a',
     '-vf',vf,'-c:v','libx264','-preset','medium','-crf','21','-maxrate','3200k','-bufsize','6400k','-pix_fmt','yuv420p',
     '-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',f'{OUT}/short_final.mp4']
subprocess.run(cmd,check=True)
print('listo',f'{OUT}/short_final.mp4',os.path.getsize(f'{OUT}/short_final.mp4')//1024,'KB')
