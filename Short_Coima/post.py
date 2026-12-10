# post.py — edición de "When the police ask for Robux" (voces en español, subtítulos en inglés, interfaz de stream)
# uso: python3 post.py tomas/toma2.mkv  -> final/short_final.mp4 + subtitulos_en.ass/.srt
import subprocess, sys, os, json, re
SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 61.8; FPS = 30
F0, FN = map(int, open('marcas.txt').read().split())
CX, CY, CW, CH = map(int, open('crop.txt').read().split())
G = json.load(open('guion.json', encoding='utf8'))
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
# ---------- subtítulos (se parten por frases, tiempo proporcional a las letras) ----------
SUB = []
for L in G['lineas']:
    if L['quien'] == 'TTS' or L['id'] >= 21: continue
    a, b = L['inicio'], L['inicio'] + L['dur'] + 0.15
    partes = [p.strip() for p in re.split(r'(?<=[.?!…])\s+', L['texto_en']) if p.strip()]
    tot = sum(len(p) for p in partes); t = a
    for p in partes:
        d = (b - a) * len(p) / tot
        SUB.append((t, t + d - 0.04, p)); t += d
def partir(tx, n=24):
    if len(tx) <= n: return tx
    pal = tx.split(); best = None
    for i in range(1, len(pal)):
        l1, l2 = ' '.join(pal[:i]), ' '.join(pal[i:])
        s = max(len(l1), len(l2))
        if best is None or s < best[0]: best = (s, l1 + '\\N' + l2)
    return best[1]
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,64,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,2,70,130,560,1
Style: Live,Archivo Black,46,&H00FFFFFF,&H00FFFFFF,&H002020E0,&H002020E0,0,0,0,0,100,100,1,0,3,10,0,7,60,60,90,1
Style: Viewers,Archivo Black,44,&H00FFFFFF,&H00FFFFFF,&H50000000,&H50000000,0,0,0,0,100,100,0,0,3,10,0,7,275,60,92,1
Style: Chat,Archivo Black,38,&H00FFFFFF,&H00FFFFFF,&H78000000,&H78000000,0,0,0,0,100,100,0,0,3,12,0,7,60,60,170,1
Style: Alerta,Archivo Black,62,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,1,0,1,7,3,8,60,60,300,1
Style: AlertaMsg,Archivo Black,46,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,8,80,80,470,1
Style: Inv,Archivo Black,70,&H0060FF7A,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,1,0,1,8,3,8,60,60,330,1
Style: Top,Archivo Black,84,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,1,0,1,8,3,5,70,70,0,1
Style: Cta,Archivo Black,120,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,4,8,60,60,250,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
def ev(a, b, st, tx, fx='', layer=0): return "Dialogue: %d,%s,%s,%s,,0,0,0,,%s%s\n" % (layer, ts(a), ts(b), st, fx, tx)
for a, b, tx in SUB: ass += ev(a, b, 'Sub', partir(tx), '{\\fad(60,60)}')
# interfaz del stream (hasta que Max sube al patrullero)
FIN_UI = 55.3
ass += ev(0.0, FIN_UI, 'Live', '● LIVE', '{\\fad(200,150)}', 2)
ass += ev(0.0, FIN_UI, 'Viewers', '1 viewer', '{\\fad(200,150)}', 2)
ass += ev(1.2, 7.5, 'Chat', '{\\c&H6FD0FF&}ComisarioTorres:{\\c&HFFFFFF&} safe travels, kid!', '{\\fad(150,200)}', 2)
ass += ev(36.6, 39.2, 'Chat', '{\\c&H6FD0FF&}ComisarioTorres:{\\c&HFFFFFF&} keep filming.', '{\\fad(150,200)}', 2)
# inventario
ass += ev(31.95, 33.4, 'Inv', 'INVENTORY: 100 R$', '{\\fscx50\\fscy50\\t(0,140,\\fscx110\\fscy110)\\t(140,260,\\fscx100\\fscy100)\\fad(0,150)}', 3)
# donaciones (el texto del TTS va dentro de la alerta)
POP = '{\\fscx40\\fscy40\\t(0,160,\\fscx112\\fscy112)\\t(160,300,\\fscx100\\fscy100)\\fad(0,250)}'
ass += ev(44.4, 50.2, 'Alerta', 'ComisarioTorres donated\\N200 ROBUX!', POP, 3)
for a, b, tx in [(44.9, 46.4, 'To pay the fine.'), (46.5, 47.4, 'Chávez.'), (47.4, 48.3, 'Ramos.'), (48.3, 49.55, 'My office.'), (49.55, 50.4, 'NOW.')]:
    ass += ev(a, b, 'AlertaMsg', tx, '{\\fad(80,80)}', 3)
ass += ev(52.45, 55.3, 'Alerta', 'ComisarioTorres donated\\N1 ROBUX', POP, 3)
for a, b, tx in [(52.8, 53.8, 'And you, young man.'), (54.1, 55.3, 'Get your SOAR.')]:
    ass += ev(a, b, 'AlertaMsg', tx, '{\\fad(80,80)}', 3)
# pregunta final y llamado a suscribirse
ass += ev(57.95, 59.65, 'Top', 'Would YOU have\\Npaid the bribe?', '{\\fad(150,150)}', 3)
ass += ev(59.75, DUR, 'Cta', 'SUBSCRIBE\\NFOR MORE!', '{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}', 3)
open(f'{OUT}/subtitulos_en.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = SUB + [(44.9, 50.4, 'ComisarioTorres donated 200 Robux: To pay the fine. Chávez. Ramos. My office. NOW.'),
               (52.8, 55.3, 'ComisarioTorres donated 1 Robux: And you, young man. Get your SOAR.'),
               (57.95, 59.65, 'Would YOU have paid the bribe?'), (59.75, DUR, 'SUBSCRIBE FOR MORE!')]
items.sort()
open(f'{OUT}/subtitulos_en.srt', 'w', encoding='utf-8').write(''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i, (a, b, tx) in enumerate(items)))
t0 = F0 / FPS
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,eq=gamma=1.03:saturation=1.08,scale=1080:1920:flags=lanczos,unsharp=5:5:0.6,fps=30,"
      f"fade=t=in:st=0:d=0.4,subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
cmd = ['ffmpeg', '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
       '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '2900k', '-bufsize', '6400k', '-pix_fmt', 'yuv420p',
       '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
