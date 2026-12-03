# Mezcla de audio de "Max y el ciervo que no se va": voz Piper + SFX sincronizados + música generada
import numpy as np, wave
SR=48000; DUR=41.9; N=int(SR*DUR)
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
# ---------- ambiente nocturno: viento + grillos (0-30.7) ----------
t=tt(30.7)
wind=fil(noise(30.7),80,600)*(0.6+0.4*np.sin(2*np.pi*0.13*t))
add(wind*env(len(t),1.0,1.0),0,0.05)
for k in range(3):
    f0=4200+600*k; ch=np.sin(2*np.pi*f0*t)*((np.sin(2*np.pi*(14+3*k)*t)>0.6)*(np.sin(2*np.pi*(0.7+0.2*k)*t+k)>0)).astype(float)
    add(ch*env(len(t),0.5,1.5),0,0.012,(-0.5,0.4,0.1)[k])
# fuego (0-4.6 cerca, 30.7-39.5 cerca)
def fuego(a,b,g):
    d=b-a; t=tt(d); base=fil(noise(d),200,2500)*0.4
    pops=(rng.random(len(t))<0.0009)*rng.uniform(0.5,1.5,len(t)); pops=np.convolve(pops,np.exp(-np.arange(400)/60),'same')
    add((base+fil(pops*noise(d),1500,8000)*3)*env(len(t),0.2,0.4),a,g)
fuego(0,4.7,0.07); fuego(30.7,DUR,0.08)
# ---------- Foley ----------
def paso(tm,g=0.22,pan=0):
    t=tt(0.12); s=fil(noise(0.12),100,1800)*np.exp(-t*45)+0.5*np.sin(2*np.pi*90*t)*np.exp(-t*40); add(s,tm,g,pan)
x=4.65
while x<7.35: paso(x,0.25,0.1*np.sin(x*3)); x+=0.19
paso(7.4,0.3)
# despertar: inhalación de susto 3.4 / salto 4.05
add(fil(noise(0.35),800,5000)*env(int(0.35*SR),0.05,0.2),4.0,0.12)
t=tt(0.3); add(fil(noise(0.3),60,500)*np.exp(-t*10),4.5,0.3)   # aterriza
# sting del ciervo (9.3): cuerdas disonantes + golpe
t=tt(1.6); st=sum(np.sin(2*np.pi*f*t+rng.uniform(0,6)) for f in (233,247,370,392))*np.exp(-t*1.6)*(1-np.exp(-t*40))
add(st,9.32,0.07); t=tt(0.6); add(np.sin(2*np.pi*55*t)*np.exp(-t*6),9.32,0.4)
# papel: sacar mapa 11.6 (crujido)
add(fil(noise(0.4),2000,9000)*env(int(0.4*SR),0.02,0.2)*(0.5+0.5*np.sin(2*np.pi*30*tt(0.4))),11.6,0.1)
# mordisco 17.0: crunch + masticar 17.3-18.6
t=tt(0.25); add(fil(noise(0.25),500,7000)*np.exp(-t*18)+0.6*np.sin(2*np.pi*120*t)*np.exp(-t*25),17.0,0.45)
x=17.35
while x<18.6:
    t=tt(0.1); add(fil(noise(0.1),300,3500)*np.exp(-t*35),x,0.18,0.3); x+=0.14
# trago gracioso 18.75
t=tt(0.35); add(np.sin(2*np.pi*(320-200*t/0.35)*t)*env(len(t),0.01,0.1),18.75,0.15)
# ---------- lobos ----------
def gru(a,d,g,pan,f0=70):
    t=tt(d); am=0.6+0.4*np.abs(np.sin(2*np.pi*7*t+rng.uniform(0,6)))
    s=(fil(noise(d),f0,600)*0.7+0.3*np.sign(np.sin(2*np.pi*f0*t)))*am
    add(s*env(len(t),0.15,0.3),a,g,pan)
gru(20.6,2.6,0.12,-0.6); gru(21.1,2.2,0.12,0.6,85); gru(21.6,4.8,0.16,-0.2,60); gru(22.4,4.0,0.14,0.4,75)
# aullido lejano 19.6
t=tt(2.2); f=np.interp(t,[0,0.5,1.6,2.2],[420,640,600,380]); how=np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.3,0.6)
add(how,19.5,0.06,0.5)
# ---------- RUGIDO 26.0 ----------
t=tt(1.3)
f=np.interp(t,[0,0.15,1.0,1.3],[90,140,110,70])
r=np.sin(2*np.pi*np.cumsum(f)/SR)+0.6*np.sin(2*np.pi*np.cumsum(f*2.01)/SR)+0.3*np.sign(np.sin(2*np.pi*np.cumsum(f*0.5)/SR))
r=r*(0.7+0.3*rng.standard_normal(len(t)))+fil(noise(1.3),100,3000)*1.2
r=np.tanh(r*1.5)*env(len(t),0.03,0.4)
add(r,26.0,0.5); add(r,26.03,0.25,-0.5); add(r,26.06,0.25,0.5)
t=tt(1.5); add(fil(noise(1.5),20,120)*env(len(t),0.01,0.8)*3,26.0,0.6)   # retumbe
add(fil(noise(1.4),2500,9000)*env(int(1.4*SR),0.05,0.8),26.05,0.12)          # hojas
# lobos huyen: gemidos + pasos rápidos 26.7-28.2
for k,(a,p) in enumerate([(26.7,-0.6),(26.85,0.5),(27.0,-0.2),(27.1,0.3)]):
    t=tt(0.45); f=np.interp(t,[0,0.45],[900,600]); add(np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.02,0.15),a,0.06,p)
x=26.7
while x<28.2: paso(x,0.12*(1-(x-26.7)/1.6),rng.uniform(-0.6,0.6)); x+=0.08
# ---------- amanecer: pájaros 30.7+ ----------
for k in range(9):
    a=30.9+k*0.95+rng.uniform(0,0.4); t=tt(0.25)
    f=np.interp(t,[0,0.25],[3200+300*k%3,4200]); add(np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t),0.01,0.08),a,0.04,rng.uniform(-0.7,0.7))
# giro de cabeza 33.8 (crujido de huesos) + sting
for k in range(5):
    t=tt(0.06); add(fil(noise(0.06),1500,6000)*np.exp(-t*60),33.85+k*0.12,0.25)
t=tt(1.2); add(sum(np.sin(2*np.pi*f*t) for f in (311,330,466))*np.exp(-t*2.5)*(1-np.exp(-t*60)),34.5,0.07)
# ---------- música ----------
# drone de suspenso noche (0-9.3), pulso tenso (19.4-26), cálido amanecer (30.7+)
t=tt(9.3); dr=(np.sin(2*np.pi*55*t)+0.5*np.sin(2*np.pi*82.4*t)+0.25*np.sin(2*np.pi*110.3*t))*(0.7+0.3*np.sin(2*np.pi*0.25*t))
add(dr*env(len(t),1.0,0.5),0,0.05)
# pizzicato cómico durante la negociación (11.3-16.5)
beat=60/104/2; x=11.3; k=0; nts=[294,0,349,294,392,0,349,330]
while x<16.5:
    n=nts[k%8]
    if n: t=tt(0.3); add((np.sin(2*np.pi*n*t)+0.3*np.sin(2*np.pi*2*n*t))*np.exp(-t*10),x,0.05,0.2)
    if k%2==0: t=tt(0.35); add(np.sin(2*np.pi*(73.4 if k%4==0 else 98)*t)*np.exp(-t*6),x,0.07,-0.15)
    x+=beat; k+=1
# tuba triste tras perder el mapa 17.9
for k,f in enumerate([175,165,147,131]):
    t=tt(0.32); add(np.sin(2*np.pi*f*t)*np.exp(-t*3.5)*(1+0.3*np.sin(2*np.pi*6*t)),17.95+0.3*k,0.09)
# pulso tenso lobos
x=20.0; k=0
while x<26.0:
    t=tt(0.2); add(np.sin(2*np.pi*49*t)*np.exp(-t*12),x,0.16+0.04*(x-20)/6); x+=0.42-0.12*(x-20)/6; k+=1
t=tt(6.0); add(fil(noise(6.0),200,900)*np.linspace(0,1,len(t))**2*env(len(t),0.1,0.05),20.0,0.06)  # crescendo
# acorde cálido amanecer
t=tt(DUR-30.7)
pad=sum(np.sin(2*np.pi*f*t)*(0.5+0.5*np.sin(2*np.pi*0.2*t+i)) for i,f in enumerate((196,247,294,392)))
add(pad*env(len(t),1.2,1.0),30.7,0.035)
# ---------- voz ----------
def voz(i,t,g=0.9):
    v=rd(f'audio/voces/v{i:02}.wav'); out=v.copy()
    for dly,att in [(0.031,0.12),(0.057,0.08),(0.09,0.05)]:
        d=int(dly*SR); out[d:]+=v[:-d]*att
    add(out,t,g)
for i,tm in [(1,2.3),(2,7.7),(3,10.0),(4,12.3),(5,17.9),(6,23.3),(7,28.6),(8,32.0),(9,35.0),(10,39.45)]: voz(i,tm)
# campanita del llamado a suscribirse (39.3)
for k,f in enumerate((1047,1319,1568)):
    t=tt(0.6); add(np.sin(2*np.pi*f*t)*np.exp(-t*6),39.3+0.07*k,0.05)
# ---------- master ----------
fade=np.ones(N); nf=int(0.8*SR); fade[-nf:]=np.linspace(1,0,nf); mix*=fade[:,None]
vm=np.concatenate([mix[t2i(a):t2i(b)] for a,b in [(2.4,3.9),(12.4,16.4),(23.4,25.2),(32.1,33.3)]]).mean(1)
vr=20*np.log10(np.sqrt((vm**2).mean())); sc=10**((-16.5-vr)/20); mix*=sc
mix=np.tanh(mix*1.1)/np.tanh(1.1)*0.95
w=wave.open('audio/mezcla.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((np.clip(mix,-1,1)*32767).astype(np.int16).tobytes()); w.close()
print('mezcla ok',DUR,'s, escala',round(sc,2))
