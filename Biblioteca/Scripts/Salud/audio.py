# audio.py N : voces + efectos + música generados por código -> epN/mezcla.wav
import sys,numpy as np,json,soundfile as sf
from scipy.signal import butter,sosfilt,resample_poly
from tiempos import INI,TOTAL
from lineas import G
e=int(sys.argv[1]); SR=48000; DUR=TOTAL[e]; N=int(SR*DUR); rng=np.random.default_rng(100+e)
mix=np.zeros((N,2)); mus=np.zeros((N,2)); voz=np.zeros((N,2))
tt=lambda d:np.arange(int(d*SR))/SR
def env(n,a=.005,r=.05):
    v=np.ones(n);na=max(1,min(n,int(a*SR)));nr=max(1,min(n,int(r*SR)));v[:na]=np.linspace(0,1,na);v[-nr:]*=np.linspace(1,0,nr);return v
def fil(x,lo,hi): return sosfilt(butter(2,[lo,min(hi,23000)],'band',fs=SR,output='sos'),x)
ruido=lambda d:rng.standard_normal(int(d*SR))
def add(s,t,g=1.,pan=0.,dst=None):
    dst=mix if dst is None else dst;i=int(t*SR);s=np.stack([s*(1-max(0,pan)),s*(1+min(0,pan))],1)*g
    if i<0:s=s[-i:];i=0
    j=min(N,i+len(s)); 
    if j>i:dst[i:j]+=s[:j-i]
def whoosh(t,d=.35,g=.14):x=ruido(d);add(fil(x,300,4500)*np.sin(np.linspace(0,np.pi,len(x)))**2,t-d*.4,g)
def golpe(t,g=.5,f=85):x=tt(.4);add((np.sin(2*np.pi*(f*np.exp(-x*7))*x*2)+.5*fil(ruido(.4),60,900))*np.exp(-x*11),t,g)
def pop(t,g=.22,f=880):x=tt(.09);add(np.sin(2*np.pi*(f*.5+f*1.4*np.exp(-x*60))*x)*np.exp(-x*38),t,g)
def ding(t,g=.16,f=1320):x=tt(.9);add((np.sin(2*np.pi*f*x)+.4*np.sin(2*np.pi*f*2.01*x))*np.exp(-x*6),t,g)
def boing(t,g=.3,f=170):x=tt(.55);add(np.sin(2*np.pi*np.cumsum(f*(1+.9*np.exp(-x*4)*np.sin(2*np.pi*11*x)))/SR)*np.exp(-x*5),t,g)
def paso(t,g=.1,pan=0):x=tt(.08);add(fil(ruido(.08),90,1300)*np.exp(-x*55),t,g,pan)
def pasos(a,b,per,g=.1):
    for i,t in enumerate(np.arange(a,b,per)):paso(t,g,.2 if i%2 else -.2)
def bajon(t,g=.2,f=520,d=.45):x=tt(d);add(np.sin(2*np.pi*np.cumsum(f*np.exp(-x*3))/SR)*env(len(x),.005,.12),t,g)
def sube(t,g=.16,d=.5,f=300):x=tt(d);add(np.sin(2*np.pi*np.cumsum(f*np.exp(x*2.6))/SR)*env(len(x),.02,.1),t,g)
def wah(t,g=.16):
    for i,f in enumerate((392,370,349,311)):
        d=.2 if i<3 else .6;x=tt(d);add(np.tanh(2*np.sin(2*np.pi*f*(1+.008*np.sin(2*np.pi*6*x))*x))*env(len(x),.02,.08),t+i*.22,g*.5)
def crash(t,g=.4):x=tt(1.);add(fil(ruido(1.),200,7000)*np.exp(-x*5),t,g);[pop(t+.05+rng.uniform(0,.7),.1,rng.uniform(400,1200)) for _ in range(12)]
def bip(t,g=.2,f=1250,d=.13):x=tt(d);add(np.sign(np.sin(2*np.pi*f*x))*.35*env(len(x),.004,.03),t,g)
def tictac(a,b,per=.5,g=.09):
    for i,t in enumerate(np.arange(a,b,per)):x=tt(.03);add(fil(ruido(.03),1800,7000)*np.exp(-x*150),t,g*(1 if i%2 else .7)*4)
def grito(t,g=.12,d=.4):x=tt(d);add(fil(ruido(d),500,3200)*env(len(x),.03,.2),t,g)
def crunch(t,g=.4):x=tt(.5);add(fil(ruido(.5),90,1800)*np.exp(-x*8)*(1+.8*np.sign(np.sin(2*np.pi*31*x))),t,g);golpe(t,g*.8)
def motor(a,b,g=.12):x=tt(b-a);f=np.linspace(60,210,len(x));add(np.tanh(3*np.sin(2*np.pi*np.cumsum(f)/SR))*env(len(x),.05,.3),a,g)
def fuego(t,g=.12):x=tt(1.1);add(fil(ruido(1.1),100,2500)*np.exp(-x*5),t,g,rng.uniform(-.7,.7));sube(t-.5,.03,.45,700)
def muu(t,g=.25):x=tt(1.1);f=150+35*np.sin(np.pi*x/1.1);add(fil(np.tanh(3*np.sin(2*np.pi*np.cumsum(f)/SR)),100,900)*env(len(x),.12,.35),t,g)
def dun(t,g=.4):
    for i,f in enumerate((98,92.5,82)):x=tt(.9 if i==2 else .35);add((np.sin(2*np.pi*f*x)+.5*np.sin(2*np.pi*f*2*x)+.3*np.sin(2*np.pi*f*3*x))*np.exp(-x*(3 if i==2 else 6)),t+i*.28,g*.6)
def splash(t,g=.35):x=tt(1.);add(fil(ruido(1.),300,7000)*np.exp(-x*4),t,g)
def ronca(t,g=.12):x=tt(.8);add(fil(ruido(.8),80,500)*np.sin(np.pi*x/.8)**2*(1+.7*np.sin(2*np.pi*27*x)),t,g)
def campana(t,g=.2,f=523):x=tt(1.6);add(sum(np.sin(2*np.pi*f*k*x)*a for k,a in((1,1),(2.76,.5),(5.4,.25)))*np.exp(-x*3),t,g)
FX={
1:lambda:(whoosh(.05,.4,.2),grito(.0,.08),boing(2.25,.35),pasos(2.35,8.4,.13,.16),whoosh(2.6),whoosh(5.2),whoosh(6.8),crash(8.42,.55),golpe(8.42,.5),pop(9.15),pop(10.95,.15),whoosh(13.05,.4,.2),golpe(13.12,.4),motor(13.2,15.8,.05),pasos(13.2,15.9,.12,.17),x_freno(15.95),ding(16.65,.14),tictac(17.75,18.9,.11,.05),ding(19.45,.16,1568),sube(21.72,.14),pasos(21.8,22.9,.1,.15),ding(22.95,.1),sube(24.45,.14),pasos(24.5,25.4,.1,.15),pop(25.4),pop(25.8,.2)),
2:lambda:(crunch(.02,.5),whoosh(1.75),crunch(2.5),crunch(3.5),whoosh(4.4),pop(5.65),crunch(6.7,.5),whoosh(7.2),pop(8.5,.12),golpe(10.3,.45),golpe(11.1,.2),crunch(11.25,.6),pop(11.55,.25),pop(11.65,.25,700),whoosh(13.9),sube(15.8,.12,.3),boing(15.98,.4),pop(16.3),pasos(16.4,17.05,.2,.12),dun(16.75,.3),bajon(18.85,.14),crunch(19.85,.75),crunch(20.0,.6),pop(20.4,.2),pop(21.4,.2)),
3:lambda:(pasos(.1,8.2,.52,.16),whoosh(1.65),whoosh(3.1),pop(4.5),pop(5.5,.22,1175),pop(6.42,.22,700),whoosh(8.2),sube(10.35,.12,.25,900),golpe(10.74,.55),pop(11.9,.15),ding(14.15,.2,1760),boing(14.3,.2),*[golpe(x,.8,55) for x in(14.75,15.35,15.95)],pop(16.3),pop(18.5,.2),whoosh(19.4,.6,.3),golpe(19.95,.95,50),crash(19.97,.4),pasos(20.45,21.15,.2,.1),ding(21.98,.18,1760)),
4:lambda:(whoosh(.05),golpe(.05,.3),whoosh(1.4),whoosh(3.3),bip(5.83,.4,900,.2),*[bip(t,.16) for t in(6.55,7.3,8.1,9.0,9.8,10.6,11.5,12.4,13.2)],golpe(5.9,.4),tictac(6.2,13.8,.4,.06),whoosh(6.95),whoosh(8.5),whoosh(10.4),whoosh(12.6,.5,.2),pasos(12.6,13.1,.08,.12),ding(13.8,.25,1568),ding(13.95,.2,2093),*[motor(16+i*.12,17.2+i*.1,.07) for i in range(5)],whoosh(16.2,.8,.35),whoosh(16.7,.8,.3),whoosh(17.4),pop(19.9,.2),pop(20.7,.12),ding(23.65,.14)),
5:lambda:(bajon(-.15,.2,900,.35),golpe(.2,.95,60),muu(.6,.14),muu(3.5,.3),whoosh(1.55),pop(5.2,.14),splash(7.55,.45),dun(7.5,.35),pasos(8,9.3,.12,.16),*[golpe(t,.25) for t in(8.35,8.65,8.95,9.2)],whoosh(9.3),pop(11.05,.12),*[boing(t,.28,140+20*i) for i,t in enumerate((12.5,12.95,13.4,13.85))],whoosh(14.2),pop(15.95,.12),golpe(17.1,.25),tictac(18.6,19.45,.17,.05),golpe(19.5,.6),dun(19.55,.45),grito(20.95,.12),pasos(21.1,22.1,.11,.16),whoosh(21.0),pop(22.0,.14)),
6:lambda:(pop(.1,.25),whoosh(1.25),*[x_papel(1.4+i*.28) for i in range(8)],whoosh(2.8),pop(4.25,.2),whoosh(5.75),x_flash(7.5),*[x_papel(7.7+i*.28) for i in range(7)],ding(8.8,.16),pop(9.95,.1),golpe(10.9,.45),x_flash(11.45),ronca(12.0),ronca(13.1),golpe(14.1,.9),dun(14.05,.3),pasos(15.6,19.7,.15,.15),whoosh(15.55),whoosh(17.45)),
8:lambda:(cohete(.55),whoosh(1.3),ding(2.75,.08),whoosh(4.65,.3,.2),pop(6.05,.12),silba(7.2,8.0),splash(8.02,.5),golpe(8.02,.35),tictac(8.75,10.3,.07,.045),whoosh(10.45,.25,.08),pasos(12.1,12.9,.24,.12),pop(13.9,.1),pasos(16.3,17.6,.27,.1),pop(19.9,.1),pop(22.3,.12),cohete(24.45,1.05),*[whoosh(25.45,.6,.12)],ding(26.4,.1),silba(28.4,29.28),golpe(29.3,.6),crunch(29.3,.28),*[pop(t,.08,500) for t in(29.9,30.1,31.7)],pop(31.85,.2),ding(33.9,.1,900),crunch(33.85,.18),cohete(35.42,1.25),whoosh(36.5,1.4,.3),whoosh(37.3,1.3,.25),boing(38.95,.25,150),pop(43.5,.1),silba(46.4,47.08,.16),golpe(47.1,1.0,48),crash(47.12,.5),x_flash(57.35),cohete(58.25,.5),x_flash(61.05),dun(49.65,.28),pasos(49.7,51.2,.11,.12),pop(62.85,.14),tension(66.7,68.15,.12),*[golpe(t,.3,60) for t in(66.7,67.1,67.45,67.75,68.0)],boing(68.35,.4,190),pop(69.2,.1),golpe(70.3,.4),ding(71.0,.16),ding(71.12,.12,1760),grito(70.6,.06,1.2),cohete(75.95,1.1),pop(77.55,.14),pop(78.6,.15),silba(79.9,80.72),splash(80.75,.5)),
7:lambda:(pasos(.02,1.35,.13,.17),whoosh(1.35),*[campana(1.4+i*.62,.16) for i in range(5)],whoosh(3.1),pop(4.6,.14),*[x_mordida(t) for t in(5.0,5.75)],pop(6.1,.14),paso(6.4),paso(6.9),pasos(7.7,9.25,.13,.13),pop(9.25,.1),ding(10.9,.12),pasos(11.2,12.5,.22,.08),boing(12.58,.55,190),whoosh(12.7,.6,.2),golpe(13.22,.35),boing(13.72,.55,210),golpe(14.34,.35),boing(14.72,.55,230),golpe(15.34,.35),pop(15.6,.2,1175),pasos(16.8,20.7,.11,.13),whoosh(17.5),*[fuego(t,.16) for t in np.arange(.6,20,.83)])}
def cohete(t,g=1.):golpe(t,.7*g,70);x=tt(1.3);add(fil(ruido(1.3),200,5200)*np.exp(-x*2.2)*env(len(x),.01,.4),t,.34*g);sube(t,.12*g,1.1,240)
def silba(a,b,g=.13):x=tt(b-a);add(np.sin(2*np.pi*np.cumsum(np.linspace(1700,420,len(x)))/SR)*env(len(x),.05,.03),a,g)
def pad(a,b,fs,g=.05):x=tt(b-a);add(sum(np.sin(2*np.pi*f*x)+.5*np.sin(2*np.pi*f*1.004*x) for f in fs)*env(len(x),.5,.6),a,g,0,mus)
def tension(a,b,g=.1):x=tt(b-a);add(np.sin(2*np.pi*np.cumsum(np.linspace(180,900,len(x))**1.0)/SR)*np.linspace(.15,1,len(x))*(1+.5*np.sin(2*np.pi*np.linspace(6,22,len(x))*x)),a,g)
def x_freno(t):x=tt(.7);add(fil(ruido(.7),900,3800)*env(len(x),.02,.3)*(1+.5*np.sin(2*np.pi*60*x)),t,.16);x=tt(.6);add(np.sin(2*np.pi*np.cumsum(1500*np.exp(-x*1.4))/SR)*env(len(x),.02,.2),t,.07)
def x_papel(t):x=tt(.16);add(fil(ruido(.16),1500,9000)*np.exp(-x*22),t,.13,rng.uniform(-.4,.4))
def x_flash(t):x=tt(.7);add(fil(ruido(.7),500,9000)*np.exp(-x*6),t,.25);ding(t,.12,1046);ding(t+.08,.12,1568)
def x_mordida(t):whoosh(t-.1,.2,.1);x=tt(.12);add(fil(ruido(.12),600,5000)*np.exp(-x*25),t,.35)
for i in range(len(G[e])):
    v,sr=sf.read(f'ep{e}/voces/{i+1:02}.wav'); v=resample_poly(v,2,1); v=v/np.abs(v).max()
    v=fil(v,90,12000); v=np.tanh(v/np.abs(v).max()*1.7); add(v,INI[e][i],.62,0,voz)
FX[e]()
# música: pizzicato + bajo + percusión ligera
BPM={1:138,2:120,3:112,4:126,5:124,6:116,7:140,8:124}[e]; B=60/BPM
AC={1:[(131,165,196),(147,175,220),(175,220,262),(196,247,294)],2:[(147,175,220),(131,156,196),(147,175,220),(110,139,165)],3:[(131,165,196),(110,131,165),(147,175,220),(98,123,147)],4:[(110,131,165),(117,147,175),(110,131,165),(104,131,156)],5:[(131,165,196),(156,196,233),(175,220,262),(196,247,294)],6:[(175,220,262),(131,165,196),(147,175,220),(131,165,196)],7:[(196,247,294),(165,196,247),(131,165,196),(147,185,220)],8:[(131,165,196),(147,175,220),(110,131,165),(98,123,147)]}[e]
def nota(f,t,g,p=0,k=15):x=tt(.32);add((np.sin(2*np.pi*f*x)+.4*np.sin(4*np.pi*f*x)+.15*np.sin(6*np.pi*f*x))*np.exp(-x*k)*env(len(x),.002,.04),t,g,p,mus)
SIL={1:[(16.6,19.4)],2:[(10.2,11.2)],3:[(18.4,20.0)],4:[(13.8,16.0)],5:[(18.6,20.9)],6:[(11.0,11.5),(13.9,14.4)],7:[],8:[(6.05,7.2),(38.1,46.4),(47.1,47.8),(54.1,68.3),(68.3,70.3),(77.4,78.6)]}[e]
k=0;t=0;PAT=[0,2,1,2,0,1,2,1]
while t<DUR-.3:
    if not any(a<=t<b for a,b in SIL):
        c=AC[(k//8)%4];nota(c[PAT[k%8]]*4,t,.05,.3 if k%2 else -.3)
        if k%4==0:nota(c[0]/2,t,.17,0,8);x=tt(.16);add(np.sin(2*np.pi*(50+70*np.exp(-x*40))*x)*np.exp(-x*20),t,.22,0,mus)
        if k%4==2:nota(c[2],t,.07);x=tt(.07);add(fil(ruido(.07),1500,8000)*np.exp(-x*50),t,.09,0,mus)
        if k%2:x=tt(.03);add(fil(ruido(.03),5000,14000)*np.exp(-x*120),t,.06,0,mus)
    t+=B/2;k+=1
if e==8: pad(38.1,46.3,(131,196,247,392),.035);pad(54.2,57.3,(110,165,196),.04);pad(61.3,66.6,(131,165,196,294),.045);pad(69.9,71.2,(131,196,262),.04)
n=int(.12*SR);h=np.convolve(np.abs(voz[:,0]),np.ones(n)/n,'same');duck=(1-.6*np.clip(h/.06,0,1))[:,None]
m=voz+mix*(.55+.45*duck)*.9+mus*(.35+.65*duck)
f=int(.5*SR);m[-f:]*=np.linspace(1,0,f)[:,None]
m=np.tanh(m*1.25);m=m/np.abs(m).max()*.95;sf.write(f'ep{e}/mezcla.wav',m,SR);print(e,DUR,round(20*np.log10(np.sqrt((m**2).mean())),1))
