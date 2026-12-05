import json, numpy as np, onnxruntime as ort, wave, sys
B='/mnt/user-data/uploads/Roblox/Short_BibliotecaRisa/audio/es_MX-claude-high.onnx'
cfg=json.load(open(B+'.json')); M=cfg['phoneme_id_map']
S=ort.InferenceSession(B,providers=['CPUExecutionProvider'])
SR=22050
def tts(ph, ls=1.0, seed=0):
    ids=M['^']+M['_']
    for c in ph:
        if c not in M: raise SystemExit('falta '+repr(c))
        ids+=M[c]+M['_']
    ids+=M['$']
    np.random.seed(seed)
    x=np.array([ids],dtype=np.int64)
    out=S.run(None,{'input':x,'input_lengths':np.array([x.shape[1]],dtype=np.int64),'scales':np.array([0.667,ls,0.8],dtype=np.float32)})[0]
    a=out.squeeze().astype(float)
    idx=np.where(np.abs(a)>0.02)[0]; a=a[max(0,idx[0]-int(.02*SR)):idx[-1]+int(.05*SR)]
    return a
def sil(s): return np.zeros(int(s*SR))
# cada línea: lista de (fonemas, velocidad) y pausas (número = silencio s)
L={1:[("fˈasil.",1.0)],
2:[("bwˈeno.",1.05),0.28,("ˈum pokˈito.",1.0),0.28,("mˈenos fˈasil.",1.0)],
3:[("nˈo.",0.9),0.12,("nˈo.",0.9),0.12,("nˈo.",0.9)],
4:[("nˈo.",1.0),0.16,("dˈiɣas.",1.0),0.16,("nˈaða.",1.0)],
5:[("baljˈo la pˈena.",1.05)],
6:[("ˈese ˈeɾa el plˈan.",1.1)],
7:[("¿tˈu lo aðmitiɾˈias?",1.0)],
8:[("¡suskɾˈiβete paɾa βˈeɾ mˈas!",0.95)]}
G=json.load(open('/mnt/user-data/outputs/ep/guion.json'))
TONO=1.06; OSR=44100
import os; os.makedirs('voces',exist_ok=True)
for ln in G['lineas']:
    i=ln['id']; partes=[]
    for p in L[i]:
        partes.append(sil(p) if isinstance(p,(int,float)) else tts(p[0].replace('¿','').replace('¡',''),p[1]*0.95))
    a=np.concatenate(partes)
    n=int(len(a)*OSR/SR/TONO); a=np.interp(np.linspace(0,len(a)-1,n),np.arange(len(a)),a)
    a=a/np.abs(a).max()*0.85
    with wave.open(f'voces/v{i:02}.wav','wb') as o:
        o.setnchannels(1);o.setsampwidth(2);o.setframerate(OSR);o.writeframes((a*32767).astype(np.int16).tobytes())
    print(i, round(len(a)/OSR,2), 'max', ln['max'], ln['texto'])
