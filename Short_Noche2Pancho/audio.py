# Mezcla de audio de "Night 2 of 99": voz Piper + SFX sincronizados + música generada
import numpy as np, wave
SR=48000; DUR=40.0; N=int(SR*DUR)
rng=np.random.default_rng(5)
mix=np.zeros((N,2))
def t2i(t): return int(t*SR)
def add(sig,t,gain=1.0,pan=0.0):
    i=t2i(t); s=sig*gain
    if s.ndim==1: s=np.stack([s*(1-max(0,pan)),s*(1+min(0,pan))],1)
    if i<0: s=s[-i:]; i=0
    j=min(N,i+len(s)); mix[i:j]+=s[:j-i]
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
# ---------- ambiente nocturno: viento + grillos (0-33.8) ----------
t=tt(33.8)
wind=fil(noise(33.8),80,600)*(0.6+0.4*np.sin(2*np.pi*0.13*t))
add(wind*env(len(t),1.0,1.0),0,0.05)
for k in range(3):
    f0=4200+600*k; ch=np.sin(2*np.pi*f0*t)*((np.sin(2*np.pi*(14+3*k)*t)>0.6)*(np.sin(2*np.pi*(0.7+0.2*k)*t+k)>0)).astype(float)
    cg=np.where((t>15.2)&(t<29.9),0.15,1.0)   # los grillos callan cuando llegan los lobos
    add(ch*cg*env(len(t),0.5,1.5),0,0.012,(-0.5,0.4,0.1)[k])
def fuego(a,b,g):
    d=b-a; t=tt(d); base=fil(noise(d),200,2500)*0.4
    pops=(rng.random(len(t))<0.0009)*rng.uniform(0.5,1.5,len(t)); pops=np.convolve(pops,np.exp(-np.arange(400)/60),'same')
    add((base+fil(pops*noise(d),1500,8000)*3)*env(len(t),0.2,0.6),a,g)
fuego(0,15.6,0.07); fuego(15.0,29.8,0.02); fuego(29.85,DUR,0.08)
# viento que apaga el fuego 14.8-16
t=tt(1.6); add(fil(noise(1.6),150,1500)*np.sin(np.pi*t/1.6)**2,14.7,0.22,-0.3)
# ---------- Foley ----------
def paso(tm,g=0.22,pan=0):
    t=tt(0.12); s=fil(noise(0.12),100,1800)*np.exp(-t*45)+0.5*np.sin(2*np.pi*90*t)*np.exp(-t*40); add(s,tm,g,pan)
x=6.6
while x<9.0: paso(x,0.22,0.1*np.sin(x*3)); x+=0.19
for k in range(5):   # recoge ramas 9.3-10.4
    t=tt(0.15); add(fil(noise(0.15),1200,7000)*np.exp(-t*30),9.35+k*0.22,0.16,0.2)
x=19.2
while x<20.5: paso(x,0.26,0.1*np.sin(x*3)); x+=0.16
# tropezón 20.5 + golpe 20.8
add(fil(noise(0.25),800,5000)*env(int(0.25*SR),0.01,0.15),20.5,0.15)
t=tt(0.5); add(fil(noise(0.5),40,400)*np.exp(-t*9)*2+np.sin(2*np.pi*60*t)*np.exp(-t*10),20.8,0.45)
# respawn: campanita descendente 21.3 + anillo 21.7
for k,f in enumerate((1568,1319,1047)):
    t=tt(0.35); add(np.sin(2*np.pi*f*t)*np.exp(-t*8),21.3+0.08*k,0.05)
t=tt(0.8); add(np.sin(2*np.pi*np.cumsum(np.interp(t,[0,0.8],[400,1400]))/SR)*env(len(t),0.02,0.4),21.7,0.07)
# ---------- lobos ----------
def gru(a,d,g,pan,f0=70):
    t=tt(d); am=0.6+0.4*np.abs(np.sin(2*np.pi*7*t+rng.uniform(0,6)))
    s=(fil(noise(d),f0,600)*0.7+0.3*np.sign(np.sin(2*np.pi*f0*t)))*am
    add(s*env(len(t),0.15,0.3),a,g,pan)
t=tt(2.2); f=np.interp(t,[0,0.5,1.6,2.2],[420,640,600,380]); how=np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.3,0.6)
add(how,15.3,0.07,0.5)
gru(16.0,2.8,0.12,-0.6); gru(16.6,2.6,0.12,0.6,85); gru(24.0,3.0,0.11,-0.4); gru(26.5,3.4,0.15,0.3,60); gru(27.0,2.9,0.13,-0.2,75)
# sting ojos 16.0
t=tt(1.6); st=sum(np.sin(2*np.pi*f*t+rng.uniform(0,6)) for f in (233,247,370,392))*np.exp(-t*1.6)*(1-np.exp(-t*40))
add(st,16.05,0.07); t=tt(0.6); add(np.sin(2*np.pi*55*t)*np.exp(-t*6),16.05,0.4)
# ---------- tronco cae 29.85: golpe + llamarada ----------
t=tt(1.2); add(fil(noise(1.2),30,300)*np.exp(-t*5)*2.5+np.sin(2*np.pi*50*t)*np.exp(-t*6),29.85,0.5)
t=tt(1.5); add(fil(noise(1.5),300,6000)*(1-np.exp(-t*20))*np.exp(-t*2.2),29.85,0.3)
for k,(a,p) in enumerate([(30.0,-0.6),(30.15,0.5),(30.3,-0.2),(30.4,0.3)]):
    t=tt(0.45); f=np.interp(t,[0,0.45],[900,600]); add(np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.02,0.15),a,0.06,p)
x=30.0
while x<31.5: paso(x,0.12*(1-(x-30.0)/1.6),rng.uniform(-0.6,0.6)); x+=0.08
# ---------- amanecer: pájaros 33.9+ ----------
for k in range(6):
    a=34.0+k*0.95+rng.uniform(0,0.4); t=tt(0.25)
    f=np.interp(t,[0,0.25],[3200+300*k%3,4200]); add(np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.01,0.08),a,0.04,rng.uniform(-0.7,0.7))
# whoosh del flash 33.7 + sting lobo con linterna 35.2
add(fil(noise(0.5),500,6000)*np.sin(np.pi*tt(0.5)/0.5)**2,33.55,0.12)
t=tt(1.2); add(sum(np.sin(2*np.pi*f*t) for f in (311,330,466))*np.exp(-t*2.5)*(1-np.exp(-t*60)),35.2,0.07)
# ---------- música ----------
t=tt(15.0); dr=(np.sin(2*np.pi*55*t)+0.5*np.sin(2*np.pi*82.4*t)+0.25*np.sin(2*np.pi*110.3*t))*(0.7+0.3*np.sin(2*np.pi*0.25*t))
add(dr*env(len(t),1.0,1.0),0,0.045)
# pizzicato confiado mientras junta leña (6.2-11.4)
beat=60/112/2; x=6.3; k=0; nts=[294,0,349,294,392,0,349,330]
while x<11.4:
    n=nts[k%8]
    if n: t=tt(0.3); add((np.sin(2*np.pi*n*t)+0.3*np.sin(2*np.pi*2*n*t))*np.exp(-t*10),x,0.045,0.2)
    if k%2==0: t=tt(0.35); add(np.sin(2*np.pi*(73.4 if k%4==0 else 98)*t)*np.exp(-t*6),x,0.06,-0.15)
    x+=beat; k+=1
# pulso tenso (16-20.5) y (23.4-29.85)
for a,b in [(16.0,20.5),(23.4,29.85)]:
    x=a
    while x<b:
        p=(x-a)/(b-a); t=tt(0.2); add(np.sin(2*np.pi*49*t)*np.exp(-t*12),x,0.15+0.05*p); x+=0.44-0.16*p
    t=tt(b-a); add(fil(noise(b-a),200,900)*np.linspace(0,1,len(t))**2*env(len(t),0.1,0.05),a,0.05)
# acorde cálido desde la llamarada / amanecer
t=tt(DUR-30.0)
pad=sum(np.sin(2*np.pi*f*t)*(0.5+0.5*np.sin(2*np.pi*0.2*t+i)) for i,f in enumerate((196,247,294,392)))
add(pad*env(len(t),1.5,1.0),30.0,0.035)
# ---------- voz ----------
def voz(i,t,g=0.9):
    v=rd(f'audio/voces/v{i:02}.wav'); out=v.copy()
    for dly,att in [(0.031,0.12),(0.057,0.08),(0.09,0.05)]:
        d=int(dly*SR); out[d:]+=v[:-d]*att
    add(out,t,g)
for i,tm in [(1,2.6),(2,6.2),(3,11.5),(4,16.9),(5,21.8),(6,31.3),(7,37.75)]: voz(i,tm)
for k,f in enumerate((1047,1319,1568)):
    t=tt(0.6); add(np.sin(2*np.pi*f*t)*np.exp(-t*6),37.6+0.07*k,0.05)# ---------- master ----------
fade=np.ones(N); nf=int(0.8*SR); fade[-nf:]=np.linspace(1,0,nf); mix*=fade[:,None]
vm=np.concatenate([mix[t2i(a):t2i(b)] for a,b in [(2.7,5.5),(11.6,13.9),(17.0,19.2),(31.4,32.6)]]).mean(1)
vr=20*np.log10(np.sqrt((vm**2).mean())); sc=10**((-16.5-vr)/20); mix*=sc
mix=np.tanh(mix*1.1)/np.tanh(1.1)*0.95
w=wave.open('audio/mezcla.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix,-1,1)*32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok',DUR,'s, escala',round(sc,2))
