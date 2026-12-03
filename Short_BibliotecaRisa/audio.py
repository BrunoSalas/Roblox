# Mezcla de "No te rías en la biblioteca": SFX y música generados por código + voces Piper
import numpy as np, wave
SR=48000; DUR=32.5; N=int(SR*DUR)
rng=np.random.default_rng(7)
mix=np.zeros((N,2))
def t2i(t): return int(t*SR)
def add(sig,t,gain=1.0,pan=0.0):
    i=t2i(t); s=sig*gain
    if s.ndim==1: s=np.stack([s*(1-max(0,pan)),s*(1+min(0,pan))],1)
    if i<0: s=s[-i:]; i=0
    j=min(N,i+len(s))
    if j>i: mix[i:j]+=s[:j-i]
def env(n,a=0.005,r=0.05):
    e=np.ones(n); na=max(1,int(a*SR)); nr=max(1,int(r*SR))
    e[:na]=np.linspace(0,1,na); e[-nr:]*=np.linspace(1,0,nr); return e
def tt(d): return np.arange(int(d*SR))/SR
def noise(d): return rng.standard_normal(int(d*SR))
def fil(x,lo=None,hi=None):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR)
    if lo: X[f<lo]=0
    if hi: X[f>hi]=0
    return np.fft.irfft(X,len(x))
def rd(path):
    w=wave.open(path); sr=w.getframerate(); x=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768
    if w.getnchannels()==2: x=x.reshape(-1,2).mean(1)
    if sr!=SR: x=np.interp(np.linspace(0,len(x)-1,int(len(x)*SR/sr)),np.arange(len(x)),x)
    return x
def sweep(d,f0,f1): t=tt(d); f=np.linspace(f0,f1,len(t)); return np.sin(2*np.pi*np.cumsum(f)/SR)
# ---------- ambiente: sala silenciosa (tono de cuarto) toda la pieza ----------
add(fil(noise(DUR),60,400)*env(N,0.5,0.5),0,0.012)
# ---------- tic-tac 0-1.0 y 28.6-30.0 ----------
def tic(tm,hi=True):
    t=tt(0.04); add(fil(noise(0.04),2500 if hi else 1500,9000)*np.exp(-t*160),tm,0.35)
for k in range(3): tic(0.05+0.33*k,k%2==0)
for k in range(5): tic(28.65+0.33*k,k%2==0)
# ---------- libro: abrir 1.8, BONK 2.65 ----------
add(fil(noise(0.35),1500,8000)*env(int(0.35*SR),0.03,0.2),1.8,0.12)
t=tt(0.5); bonk=(np.sin(2*np.pi*np.cumsum(np.linspace(420,180,len(t)))/SR)*np.exp(-t*9)+fil(noise(0.5),100,2000)*np.exp(-t*40)*0.6)
add(bonk,2.65,0.55)
t=tt(0.9); add(np.sin(2*np.pi*(1800+200*np.sin(2*np.pi*9*t))*t)*np.exp(-t*3)*0.5,2.8,0.05)  # pajaritos
# mirada de la bibliotecaria 3.9: dos notas de sospecha
for k,f in enumerate((233,220)):
    t=tt(0.4); add((np.sin(2*np.pi*f*t)+0.4*np.sin(2*np.pi*2*f*t))*np.exp(-t*4),3.95+0.35*k,0.09)
# libro-sombrero 6.0 (tump) y saludo 9.2 (whoosh)
t=tt(0.2); add(fil(noise(0.2),80,900)*np.exp(-t*25),6.25,0.3)
add(fil(noise(0.3),600,4000)*env(int(0.3*SR),0.1,0.15),9.2,0.08)
# ---------- la bibliotecaria se levanta 12.0 (silla) y camina 12.6-17.4 ----------
t=tt(0.45); add(fil(noise(0.45),300,2500)*(0.6+0.4*np.sin(2*np.pi*35*t))*env(len(t),0.05,0.15),12.05,0.12)
def paso(tm,g=0.3,pan=0):
    t=tt(0.15); s=fil(noise(0.15),150,3000)*np.exp(-t*50)+0.7*np.sin(2*np.pi*110*t)*np.exp(-t*35); add(s,tm,g,pan)
x=12.7
while x<17.4: paso(x,0.28+0.15*(x-12.7)/4.7,-0.4+0.4*(x-12.7)/4.7); x+=0.45
# ---------- estornudo: inhalación 19.4-20.5 + ACHÚ 20.6 ----------
for k,(a,d) in enumerate([(19.4,0.35),(19.85,0.4),(20.25,0.3)]):
    t=tt(d); add(fil(noise(d),700,4000)*np.linspace(0.3,1,len(t))*env(len(t),0.05,0.05),a,0.06+0.03*k)
add(fil(noise(0.6),400,6000)*env(int(0.6*SR),0.005,0.4),20.6,0.35)
# ---------- silencio tenso 21.4-22.0: solo un latido ----------
for tm in (21.45,21.75):
    t=tt(0.18); add(np.sin(2*np.pi*55*t)*np.exp(-t*20),tm,0.4)
# ---------- 22.0 explota: onda + desarme + dominó + libros ----------
t=tt(1.2); add(fil(noise(1.2),40,180)*env(len(t),0.01,0.9)*3,22.2,0.5)          # onda grave
add(sweep(0.9,900,120)*env(int(0.9*SR),0.01,0.4),22.2,0.12)                      # whoosh
for k in range(9):                                                               # piezas de Max cayendo
    t=tt(0.12); add(fil(noise(0.12),400,5000)*np.exp(-t*45),22.3+k*0.07+rng.uniform(0,0.05),0.2,rng.uniform(-0.6,0.6))
def crash(tm,g):
    t=tt(1.0); s=fil(noise(1.0),60,1500)*np.exp(-t*5)+fil(noise(1.0),1500,8000)*np.exp(-t*9)*0.5+np.sin(2*np.pi*60*t)*np.exp(-t*8)
    add(s,tm,g,rng.uniform(-0.3,0.5))
for k in range(5): crash(22.85+0.28*k,0.35+0.03*k)
x=22.9
while x<26.0:                                                                    # libros cayendo
    t=tt(0.1); add(fil(noise(0.1),200,4000)*np.exp(-t*50),x,rng.uniform(0.08,0.2),rng.uniform(-0.7,0.7)); x+=rng.uniform(0.05,0.14)
# ---------- 26.0 silencio; SHHH 26.6; respawn 27.8 ----------
add(fil(noise(1.0),2500,9000)*env(int(1.0*SR),0.08,0.3),26.65,0.12)
for k,f in enumerate((784,988,1175,1568)):
    t=tt(0.5); add(np.sin(2*np.pi*f*t)*np.exp(-t*5),27.8+0.06*k,0.05)
t=tt(0.25); add(fil(noise(0.25),1000,7000)*np.exp(-t*20),28.05,0.08)            # sacude el sombrero
# ---------- música ----------
# pizzicato de puntillas 1.0-12.0
beat=60/96/2; x=1.0; k=0; nts=[392,0,330,0,349,294,330,0]
while x<12.0:
    n=nts[k%8]
    if n: t=tt(0.25); add((np.sin(2*np.pi*n*t)+0.3*np.sin(2*np.pi*2*n*t))*np.exp(-t*12),x,0.045,0.2)
    if k%2==0: t=tt(0.3); add(np.sin(2*np.pi*(98 if k%4==0 else 131)*t)*np.exp(-t*7),x,0.06,-0.15)
    x+=beat; k+=1
# tensión 12.0-21.4: pulso que acelera + cuerda que sube
x=12.0
while x<21.4:
    t=tt(0.2); add(np.sin(2*np.pi*49*t)*np.exp(-t*12),x,0.12+0.06*(x-12)/9.4); x+=0.5-0.25*(x-12)/9.4
t=tt(9.4); f=np.linspace(196,311,len(t)); add(np.sin(2*np.pi*np.cumsum(f)/SR)*np.linspace(0.2,1,len(t))*env(len(t),0.5,0.1),12.0,0.025)
# caos 22.0-26.0: fanfarria cómica
for k,f in enumerate((262,330,392,523,392,523,659)):
    t=tt(0.3); add((np.sign(np.sin(2*np.pi*f*t))*0.3+np.sin(2*np.pi*f*t))*np.exp(-t*5),22.4+0.32*k,0.035)
# remate final 28.6-32.5
t=tt(DUR-28.6); pad=sum(np.sin(2*np.pi*f*t) for f in (262,330,392))*(0.6+0.4*np.sin(2*np.pi*0.5*t))
add(pad*env(len(t),0.6,1.0),28.6,0.02)
# ---------- voces ----------
def voz(i,t,g=0.9):
    v=rd(f'audio/voces/v{i:02}.wav'); out=v.copy()
    for dly,att in [(0.031,0.15),(0.057,0.1),(0.09,0.07)]:   # eco de sala
        d=int(dly*SR); out[d:]+=v[:-d]*att
    add(out,t,g)
voz(1,22.05,1.0)   # risa de Max
voz(2,20.55,0.9)   # ¡Achú!
voz(3,30.2,0.95)   # ¡Suscríbete para ver más!
for k,f in enumerate((1047,1319,1568)):   # pop del llamado
    t=tt(0.6); add(np.sin(2*np.pi*f*t)*np.exp(-t*6),30.0+0.07*k,0.05)
# ---------- master ----------
fade=np.ones(N); nf=int(0.5*SR); fade[-nf:]=np.linspace(1,0,nf); mix*=fade[:,None]
vm=np.concatenate([mix[t2i(a):t2i(b)] for a,b in [(22.05,24.0),(30.2,31.6)]]).mean(1)
vr=20*np.log10(np.sqrt((vm**2).mean())); sc=10**((-15.5-vr)/20); mix*=sc
mix=np.tanh(mix*1.1)/np.tanh(1.1)*0.95
w=wave.open('audio/mezcla.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix,-1,1)*32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok',DUR,'s, escala',round(sc,2))
