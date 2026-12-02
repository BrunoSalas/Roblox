# post.py — edición del short "Cuando el cartel dice NO TOCAR"
# uso: python3 post.py toma.mkv   (detecta marcas verde/negro, recorta 9:16, gira, subtítulos EN, audio)
import subprocess, sys, json, numpy as np, os
SRC=sys.argv[1]; OUT=sys.argv[2] if len(sys.argv)>2 else 'final'
os.makedirs(OUT,exist_ok=True)
DUR=28.0; FPS=30
def probe(p):
    j=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate','-of','json',p]))
    s=j['streams'][0]; return s['width'],s['height']
W,H=probe(SRC)
# --- marks on 96x54 frames
small=subprocess.run(['ffmpeg','-v','error','-i',SRC,'-vf','fps=30,scale=96:54','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
fr=np.frombuffer(small,np.uint8).reshape(-1,54,96,3).astype(int)
c=fr[:,20:34,40:56]
green=((c[...,1]>200)&(c[...,0]<60)&(c[...,2]<60)).mean((1,2))>0.8
gi=np.where(green)[0]
F0=gi[-1]+1
side=fr[:,10:44,30:66].sum(3).mean((1,2))
blk=np.where((np.arange(len(fr))>F0+FPS*20)&(side<30))[0]
FN=blk[0] if len(blk) else F0+int(DUR*FPS)
print('F0',F0,'FN',FN,'dur',(FN-F0)/FPS)
# --- viewport bbox from a full-res green frame
full=subprocess.run(['ffmpeg','-v','error','-ss',str((gi[-1]-2)/FPS),'-i',SRC,'-frames:v','1','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
g=np.frombuffer(full,np.uint8).reshape(H,W,3).astype(int)
m=(g[...,1]>200)&(g[...,0]<70)&(g[...,2]<70)
ys,xs=np.where(m); x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max()
vh=y1-y0+1; vw=x1-x0+1
# ignore top-left roblox buttons by cropping a bit
CH=vh-8; CW=int(round(CH/0.5625)); CW-=CW%2; CH-=CH%2
CX=x0+(vw-CW)//2; CY=y0+4
print('vp',x0,y0,vw,vh,'crop',CX,CY,CW,CH)
# --- subtitles (ASS, 1080x1920)
def ts(t): h=int(t//3600); m_=int(t%3600//60); s=t%60; return '%d:%02d:%05.2f'%(h,m_,s)
SUB=[(5.15,7.10,"Relax. I'm not one of those guys."),
     (11.2,13.15,"Just... measuring the distance."),
     (14.7,15.65,"See? Nothing happen—"),
     (23.5,24.5,"...Totally part of the plan.")]
ass="""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,72,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,2,90,170,560,1
Style: Hook,Archivo Black,74,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,7,3,8,70,70,250,1
Style: Ask,Archivo Black,86,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,7,3,8,80,80,300,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
ass+="Dialogue: 0,%s,%s,Hook,,0,0,0,,{\\fad(80,200)}WHEN THE SIGN SAYS\\N\"DO NOT TOUCH\"\n"%(ts(0.0),ts(2.6))
for a,b,tx in SUB: ass+="Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n"%(ts(a),ts(b),tx)
ass+="Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(200,0)}Would YOU\\Nhave touched it?\n"%(ts(27.0),ts(DUR))
open(f'{OUT}/subtitulos_en.ass','w').write(ass)
srt=''
for i,(a,b,tx) in enumerate([(0.0,2.6,'WHEN THE SIGN SAYS "DO NOT TOUCH"')]+SUB+[(27.0,DUR,'Would YOU have touched it?')]):
    f=lambda t:'%02d:%02d:%02d,%03d'%(int(t//3600),int(t%3600//60),int(t%60),int(round((t%1)*1000)))
    srt+=f"{i+1}\n{f(a)} --> {f(b)}\n{tx}\n\n"
open(f'{OUT}/subtitulos_en.srt','w').write(srt)
# --- render
t0=F0/FPS
vf=f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,fps=30,ass={OUT}/subtitulos_en.ass,fade=t=out:st={DUR-0.6}:d=0.6"
cmd=['ffmpeg','-y','-v','error','-ss',f'{t0:.4f}','-t',str(DUR),'-i',SRC,'-i','mezcla.wav','-map','0:v','-map','1:a',
     '-vf',vf,'-c:v','libx264','-preset','veryfast','-crf','21','-maxrate','3200k','-bufsize','6400k','-pix_fmt','yuv420p',
     '-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',f'{OUT}/short_final.mp4']
subprocess.run(cmd,check=True)
print('listo',f'{OUT}/short_final.mp4')
