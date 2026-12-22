# post.py N toma.mp4 : recorte vertical + subtítulos palabra por palabra + mezcla -> epN/short_final.mp4
import sys,subprocess,os,re
from marcas import marcas; from tiempos import lineas,TOTAL
e=int(sys.argv[1]); SRC=sys.argv[2]; D=TOTAL[e]; import json as J
if e==8: s=J.loads(subprocess.run(['ffprobe','-v','error','-select_streams','v','-show_entries','stream=width,height','-of','json',SRC],capture_output=True,text=True).stdout)['streams'][0]; t0=-.02; dur=D
else: s,_,o=marcas(SRC); t0=o[0][0]; dur=o[0][1]-t0
W,H=s['width'],s['height']; cw=round(H/0.5625/2)*2
AMA='&H0033D7FF&'
def ts(t): t=max(0,t); return '%d:%02d:%05.2f'%(int(t//3600),int(t%3600//60),t%60)
ev=[]
def E(a,b,st,tx,l=0): ev.append(f'Dialogue: {l},{ts(a)},{ts(b)},{st},,0,0,0,,{tx}\n')
COL={'Leo':'&H008F8CFF&','Ella':'&H00D79BFF&','Mama':'&H00D8F07A&','Abuela':'&H00F5B0D8&'}
srt=[]
for q,tx,a,b,off in lineas(e):
    pal=tx.split(); 
    # trozos de hasta 3 palabras / 17 letras
    ch=[];c=[]
    for p in pal:
        if c and (len(' '.join(c+[p]))>17 or len(c)==3 or c[-1][-1] in '.?!…,:'): ch.append(c);c=[]
        c.append(p)
    ch.append(c); tot=sum(len(' '.join(c))+1 for c in ch); t=a
    for i,c in enumerate(ch):
        d=(b-a)*(len(' '.join(c))+1)/tot; fin=t+d if i<len(ch)-1 else b+.18
        # palabra activa en amarillo
        ws=sum(len(w)+1 for w in c); u=t
        for k,w in enumerate(c):
            dw=d*(len(w)+1)/ws; f2=u+dw if k<len(c)-1 else fin
            base=COL.get(q,'&H00FFFFFF&')
            txt=' '.join(('{\\c'+AMA+'}'+x.upper()+'{\\c'+base+'}') if j==k else x.upper() for j,x in enumerate(c))
            pop='{\\fscx82\\fscy82\\t(0,90,\\fscx104\\fscy104)\\t(90,150,\\fscx100\\fscy100)}' if k==0 else ''
            E(u,f2,'Sub',pop+'{\\c'+base+'}'+txt); u+=dw
        t+=d
    srt.append((a,b+.15,tx))
P='{\\fscx40\\fscy40\\t(0,150,\\fscx112\\fscy112)\\t(150,260,\\fscx100\\fscy100)\\fad(0,120)}'
REG={1:(1.5,5.1,'SI DICES «NO ME GUSTA»…\\NTUS PIES TE DELATAN'),2:(1.85,4.4,'MAMÁ SE ENOJA =\\NLA CASA SE ENCOGE'),3:(1.7,4.5,'SI DEBES,\\NLO CARGAS'),4:(1.45,4.7,'SI CAMBIA A VERDE…\\NDESAPARECEMOS'),5:(1.65,5.1,'SI TE LA CREES…\\NSE VUELVE REAL'),6:(1.3,4.2,'5 MINUTITOS =\\N10 AÑOS'),7:(1.35,4.5,'PROMESAS A LA FUERZA'),8:(1.4,4.6,'SI NADIE TE DICE «SALUD»…\\NSALES VOLANDO')}[e]
E(REG[0],REG[1],'Regla',P+REG[2],3)
FIN={1:(26.0,'¿QUIÉN «NO» TE GUSTA? 👇'),2:(21.5,'¿TU MAMÁ TAMBIÉN? 👇'),3:(21.9,'¿A QUIÉN LE DEBES? 👇'),4:(23.3,'¿LA COMPRARÍAS? 👇'),5:(22.1,'NO VOLTEES…'),6:(18.2,'ETIQUETA AL DORMILÓN 👇'),7:(18.6,'¿QUÉ PROMETISTE? 👇'),8:(73.2,'¿A QUIÉN NO LE\\NDIRÍAS SALUD?')}[e]
E(FIN[0],77.4 if e==8 else D,'Regla',P+FIN[1].replace(' 👇',''),3)
if e==8:
    for a,b,tx in((4.75,6.05,'ALTURA: 30 METROS'),(25.6,28.6,'ALTURA: 90 METROS'),(38.3,41.7,'ALTURA: LA LUNA'),(57.5,61.0,'AYER'),(78.75,81.2,'¡SUSCRÍBETE!')): E(a,b,'Regla',P+tx,3)
if e==6:
    for a,tx in((7.55,'10 AÑOS DESPUÉS'),(11.55,'20 AÑOS DESPUÉS')): E(a,a+1.3,'Regla',P+tx,3)
ass='''[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,86,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,8,3,2,60,60,540,1
Style: Regla,Archivo Black,72,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,8,3,8,50,50,240,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
'''+''.join(ev)
d=f'ep{e}'; open(d+'/subtitulos_es.ass','w').write(ass)
st=lambda t:'%02d:%02d:%02d,%03d'%(t//3600,t%3600//60,t%60,round(t%1*1000)%1000)
open(d+'/subtitulos_es.srt','w').write(''.join(f'{i+1}\n{st(a)} --> {st(b)}\n{x}\n\n' for i,(a,b,x) in enumerate(srt)))
print(e,'t0',round(t0,3),'dur toma',round(dur,3),'esperada',D)
FL="hue=s=0.45:enable='between(t,57.4,61.08)',colorbalance=rm=.12:bm=-.14:enable='between(t,57.4,61.08)'," if e==8 else ''
vf=f"fps=30,crop={cw}:{H},transpose=2,scale=1080:1920:flags=lanczos,unsharp=5:5:0.5,eq=saturation=1.06:contrast=1.03,{FL}subtitles={d}/subtitulos_es.ass,fade=t=out:st={D-.5}:d=0.5"
subprocess.run(['ffmpeg','-y','-v','error','-ss',f'{max(0,t0+.02):.3f}','-t',str(D),'-i',SRC,'-i',d+'/mezcla.wav','-vf',vf,'-map','0:v','-map','1:a','-c:v','libx264','-preset','medium','-crf','19','-maxrate','6000k','-bufsize','12000k','-pix_fmt','yuv420p','-af','loudnorm=I=-14:TP=-1.2:LRA=9','-ar','48000','-c:a','aac','-b:a','192k','-t',str(D),'-movflags','+faststart',d+'/short_final.mp4'],check=True)
print(os.path.getsize(d+'/short_final.mp4')/1e6,'MB')
