# Mezcla de audio del short "Cuando el cartel dice NO TOCAR": voz TTS + SFX sincronizados con los VFX + música
import numpy as np, wave, sys
SR=48000; DUR=28.0; N=int(SR*DUR)
rng=np.random.default_rng(3)
mix=np.zeros((N,2))
def t2i(t): return int(t*SR)
def add(sig,t,gain=1.0,pan=0.0):
    i=t2i(t); s=sig*gain
    if s.ndim==1: s=np.stack([s*(1-max(0,pan)),s*(1+min(0,pan))],1)
    j=min(N,i+len(s)); mix[i:j]+=s[:j-i]
def env(n,a=0.005,r=0.05):
    e=np.ones(n); na=max(1,int(a*SR)); nr=max(1,int(r*SR))
    e[:na]=np.linspace(0,1,na); e[-nr:]*=np.linspace(1,0,nr); return e
def tt(d): return np.arange(int(d*SR))/SR
def noise(d): return rng.standard_normal(int(d*SR))
def lp(x,a):  # simple one-pole lowpass, a in (0,1)
    y=np.zeros_like(x); acc=0.0
    for i in range(len(x)): acc+=a*(x[i]-acc); y[i]=acc
    return y
def lpf(x,cut):  # FFT lowpass
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); X[f>cut]=0; return np.fft.irfft(X,len(x))
def hpf(x,cut):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); X[f<cut]=0; return np.fft.irfft(X,len(x))
def bpf(x,lo,hi):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); X[(f<lo)|(f>hi)]=0; return np.fft.irfft(X,len(x))
def rd(path):
    w=wave.open(path); x=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768
    if w.getnchannels()==2: x=x.reshape(-1,2).mean(1)
    return x
# ---------- SFX ----------
# button hum (0 - 13.3), pulses with button glow: f 5.5 rad/s (8.3-9.0: 14 rad/s, louder)
t=tt(13.3); f=np.where((t>8.3)&(t<9.0),14,5.5)
ph=np.cumsum(f)/SR
puls=0.5+0.5*np.sin(ph)
hum=(np.sin(2*np.pi*60*t)+0.5*np.sin(2*np.pi*120*t)+0.25*np.sin(2*np.pi*180*t+1))*(0.35+0.65*puls)
hum*=np.where((t>8.3)&(t<9.0),1.9,1.0)
hum*=env(len(t),0.3,0.01)
add(hum,0,0.045)
# fluorescent ambience (room tone) throughout except dip after press
t=tt(DUR); room=bpf(noise(DUR),900,4000)*0.5+np.sin(2*np.pi*100*t)*0.4
roomg=np.ones(len(t)); roomg[(t>13.3)&(t<14.6)]=0.25
add(room*roomg*env(len(t),0.5,0.7),0,0.012)
# tube flicker buzz 8.45-8.8 and 15.65-15.95
for a,b in [(8.45,8.8),(15.65,15.95)]:
    tb=tt(b-a); g=((tb*30)%3<1.4).astype(float)
    add(np.sign(np.sin(2*np.pi*120*tb))*g*env(len(tb)),a,0.05,0.3)
# door: unlock beep 2.0, hiss 2.0-2.7, slide 2.0-2.65, close 4.4-5.1 + thunk
tb=tt(0.12); add(np.sin(2*np.pi*1320*tb)*env(len(tb),0.002,0.03),1.95,0.12)
hiss=hpf(noise(0.9),2500)*env(int(0.9*SR),0.01,0.6); add(hiss,2.0,0.18)
tb=tt(0.65); slide=lpf(noise(0.65),700)*env(len(tb),0.05,0.2)+0.3*np.sin(2*np.pi*(90+40*tb)*tb); add(slide,2.0,0.25)
tb=tt(0.7); add(lpf(noise(0.7),600)*env(len(tb),0.05,0.2),4.4,0.18)
tb=tt(0.25); thunk=np.sin(2*np.pi*70*tb)*np.exp(-tb*25)+lpf(noise(0.25),400)*np.exp(-tb*30); add(thunk,5.08,0.5)
# footsteps
def step(tm,g=0.25):
    tb=tt(0.12); s=lpf(noise(0.12),1800)*np.exp(-tb*45)+0.6*np.sin(2*np.pi*110*tb)*np.exp(-tb*40); add(s,tm,g,rng.uniform(-0.2,0.2))
for a,b,per in [(2.55,4.15,0.30),(7.4,8.85,0.36),(10.2,11.05,0.29)]:
    x=a
    while x<b: step(x); x+=per
# shoe scuff on stop
step(8.88,0.3)
# click 13.3 + sparks crackle
tb=tt(0.06); click=(np.sin(2*np.pi*2200*tb)+hpf(noise(0.06),3000))*np.exp(-tb*120); add(click,13.3,0.5)
tb=tt(0.5); crack=hpf(noise(0.5),3500)*(rng.random(len(tb))<0.004)*2*np.exp(-tb*7); add(crack,13.31,0.12)
tb=tt(0.35); add(np.sin(2*np.pi*(180-120*tb)*tb)*np.exp(-tb*9),13.32,0.12)   # power-down
# latch clack 15.65
tb=tt(0.15); clack=(lpf(noise(0.15),2500)+np.sin(2*np.pi*300*tb))*np.exp(-tb*45); add(clack,15.65,0.55)
tb=tt(0.3); add(np.sin(2*np.pi*880*tb)*((tb*12)%2<1)*env(len(tb)),15.66,0.06)   # warning blips
# trapdoor drop: whoosh 16.1-16.8 + door bang 16.42
tb=tt(0.75); wh=bpf(noise(0.75),300,2500)*np.sin(np.pi*tb/0.75)**2; add(wh,16.08,0.35)
tb=tt(0.5); bang=np.sin(2*np.pi*65*tb)*np.exp(-tb*14)+lpf(noise(0.5),1200)*np.exp(-tb*20)+0.4*np.sin(2*np.pi*410*tb)*np.exp(-tb*18); add(bang,16.42,0.5,-0.3); add(bang,16.45,0.45,0.3)
# boing on mat 16.75
tb=tt(0.7); fb=140+90*np.exp(-tb*6)*np.cos(2*np.pi*9*tb); boing=np.sin(2*np.pi*np.cumsum(fb)/SR)*np.exp(-tb*4.5); add(boing,16.75,0.45)
tb=tt(0.25); add(lpf(noise(0.25),300)*np.exp(-tb*14),16.75,0.5)
# mat creak settle
tb=tt(0.3); add(bpf(noise(0.3),200,900)*np.exp(-tb*10),17.25,0.15)
# pit sign: fluorescent starter pings + buzz 19.3-19.95 then steady hum
tb=tt(0.65); g=(((tb*20)%3)<1.3)|(tb*20>9); ping=np.sin(2*np.pi*2400*tb)*np.exp(-((tb*20)%3)*2)*g
add(ping+0.4*np.sign(np.sin(2*np.pi*120*tb))*g,19.3,0.06)
tb=tt(DUR-19.95-0.2); add((np.sin(2*np.pi*120*tb)+0.3*np.sin(2*np.pi*240*tb))*env(len(tb),0.05,0.3),19.95,0.02)
# sitting up cloth rustle 18.5
add(bpf(noise(0.5),800,5000)*env(int(0.5*SR),0.05,0.3),18.5,0.08)
# climbing clanks on rungs
x=21.2
while x<22.6: tb=tt(0.18); add((np.sin(2*np.pi*1100*tb)+0.6*np.sin(2*np.pi*1730*tb))*np.exp(-tb*25),x,0.12,0.2); x+=0.35
tb=tt(0.25); add(lpf(noise(0.25),900)*np.exp(-tb*18),23.0,0.3)   # foot on floor
# trapdoor closes 23.0-23.6 hydraulic + thud + green chime 23.6
tb=tt(0.6); add((lpf(noise(0.6),500)*0.6+0.3*np.sin(2*np.pi*(80+60*tb)*tb))*env(len(tb),0.05,0.1),23.0,0.25)
tb=tt(0.3); add(np.sin(2*np.pi*60*tb)*np.exp(-tb*16)+lpf(noise(0.3),500)*np.exp(-tb*25),23.58,0.45)
for k,fq in enumerate([988,1319]): tb=tt(0.12); add(np.sin(2*np.pi*fq*tb)*env(len(tb),0.002,0.06),23.65+0.1*k,0.08)
# hat adjust cloth
add(bpf(noise(0.35),1500,6000)*env(int(0.35*SR),0.05,0.2),23.55,0.06)
# rumble 24.65-25.3
tb=tt(0.9); add(lpf(noise(0.9),120)*env(len(tb),0.1,0.3)*3,24.6,0.4)
# hatch flip clanks
for tm in (24.95,25.12):
    tb=tt(0.3); add((np.sin(2*np.pi*520*tb)+lpf(noise(0.3),1500))*np.exp(-tb*20),tm,0.3,0.3)
# steam
add(hpf(noise(1.2),2000)*env(int(1.2*SR),0.02,0.9),24.9,0.16,0.3)
# hydraulic rise 25.1-26.0
tb=tt(0.95); rise=np.sin(2*np.pi*np.cumsum(90+120*tb)/SR)*0.6+lpf(noise(0.95),700)*0.5; add(rise*env(len(tb),0.05,0.1),25.1,0.22,0.3)
# ding 26.0
tb=tt(1.2); ding=(np.sin(2*np.pi*1568*tb)+0.5*np.sin(2*np.pi*3136*tb))*np.exp(-tb*3.5); add(ding,26.0,0.22,0.3)
# button 2 hum
tb=tt(DUR-26.0); add((np.sin(2*np.pi*60*tb)+0.5*np.sin(2*np.pi*120*tb))*(0.35+0.65*(0.5+0.5*np.sin(6*(tb+26.0))))*env(len(tb),0.2,0.6),26.0,0.035,0.3)
# CCTV camera servo whir (subtle) at 13.6
tb=tt(0.4); add(np.sin(2*np.pi*(700+200*tb)*tb)*0.5*env(len(tb),0.05,0.1),13.7,0.05,-0.6)
# ---------- music: playful pizzicato loop, stops 13.3-14.6 (silence beat) & 15.65 cut, sting at end ----------
BPM=112; beat=60/BPM
def pluck(fq,d=0.35):
    tb=tt(d); return (np.sin(2*np.pi*fq*tb)+0.3*np.sin(2*np.pi*2*fq*tb))*np.exp(-tb*9)
def bass(fq,d=0.4):
    tb=tt(d); return np.sin(2*np.pi*fq*tb)*np.exp(-tb*5)
notes=[392,0,466,392,523,0,466,0]   # G minor-ish sneaky
bassn=[98,98,116.5,98]
def music(a,b,g=1.0,sneaky=True):
    x=a; k=0
    while x<b-0.05:
        n=notes[k%8]
        if n: add(pluck(n*(1 if sneaky else 1.5)),x,0.06*g,0.25)
        if k%2==0: add(bass(bassn[(k//2)%4]),x,0.09*g,-0.15)
        x+=beat/2; k+=1
music(0.0,13.3,1.0)
music(14.6,15.65,0.8)
# after the fall: comedic tuba-ish descending at 16.8
for k,fq in enumerate([196,185,175,147]):
    tb=tt(0.28); add(np.sin(2*np.pi*fq*tb)*np.exp(-tb*4)*(1+0.3*np.sin(2*np.pi*6*tb)),16.85+0.28*k,0.11)
music(18.5,24.6,0.7)
# end sting
for fq in (392,494,587):
    tb=tt(1.4); add(np.sin(2*np.pi*fq*tb)*np.exp(-tb*1.8),26.95,0.06)
# ---------- voice (Max) with light room reverb ----------
def voice(path,t,g,cut=None,whisper=False):
    v=rd(path)
    if cut: n=int(cut*SR); v=v[:n]*env(n,0.001,0.015)
    if whisper: v=hpf(v,250)*0.7
    # small room: 3 taps
    out=v.copy()
    for dly,att in [(0.023,0.18),(0.041,0.12),(0.067,0.07)]:
        d=int(dly*SR); out[d:]+=v[:-d]*att
    add(out,t,g)
voice('l1.wav',5.15,0.9)
voice('l2.wav',11.2,0.75,whisper=True)
voice('l3.wav',14.7,0.95,cut=1.0)
voice('l4.wav',23.5,0.85)
# ---------- master ----------
fade=np.ones(N); nf=int(0.7*SR); fade[-nf:]=np.linspace(1,0,nf); mix*=fade[:,None]
vm=np.concatenate([mix[t2i(5.2):t2i(7.0)],mix[t2i(14.7):t2i(15.6)],mix[t2i(23.5):t2i(24.4)]]).mean(1)
vr=20*np.log10(np.sqrt((vm**2).mean()))
sc=10**((-17.0-vr)/20); mix=mix*sc
mix=np.tanh(mix*1.1)/np.tanh(1.1)*0.95
pk=sc
w=wave.open('mezcla.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((mix*32767).astype(np.int16).tobytes()); w.close()
print('ok peak',pk)
