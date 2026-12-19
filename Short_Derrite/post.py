# post.py — edición de "La ciudad donde todos se derriten" (voz y subtítulos en español)
# uso: python3 post.py tomas/toma.mkv  -> final/short_final.mp4 + final/subtitulos_es.ass/.srt
import subprocess, sys, os, json, re
SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 65.0; FPS = 30
F0, FN = map(int, open('marcas.txt').read().split())
CX, CY, CW, CH = map(int, open('crop.txt').read().split())
G = json.load(open('guion.json', encoding='utf8'))
T = json.load(open('audio/tiempos.json', encoding='utf8')) if os.path.exists('audio/tiempos.json') else {}
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
# ---------- subtítulos (frases cortas, tiempo proporcional a las letras dentro de cada línea) ----------
SUB = []
for L in G['lineas']:
    if L['id'] >= 21: continue          # la pregunta y el llamado van con estilo propio
    a = T.get(str(L['id']), {}).get('inicio', L['inicio'])
    b = T.get(str(L['id']), {}).get('fin', L['fin']) + 0.15
    partes = [p.strip() for p in re.split(r'(?<=[.?!…:])\s+', L['texto']) if p.strip()]
    tot = sum(len(p) for p in partes); t = a
    for p in partes:
        d = (b - a) * len(p) / tot
        SUB.append((t, t + d - 0.04, p)); t += d
def partir(tx, n=18):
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
Style: Sub,Archivo Black,78,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,2,70,130,560,1
Style: Regla,Archivo Black,84,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,1,0,1,8,3,8,60,60,230,1
Style: Top,Archivo Black,80,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,1,0,1,8,3,2,60,60,500,1
Style: Cta,Archivo Black,108,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,4,8,60,60,250,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
def ev(a, b, st, tx, fx='', layer=0): return "Dialogue: %d,%s,%s,%s,,0,0,0,,%s%s\n" % (layer, ts(a), ts(b), st, fx, tx)
for a, b, tx in SUB: ass += ev(a, b, 'Sub', partir(tx), '{\\fad(60,60)}')
POP = '{\\fscx40\\fscy40\\t(0,170,\\fscx112\\fscy112)\\t(170,300,\\fscx100\\fscy100)\\fad(0,200)}'
# textos arriba en amarillo
ass += ev(0.3, 3.4, 'Regla', '30 SEG SECO\\N= TE DERRITES', POP, 3)
ass += ev(33.2, 36.1, 'Regla', '¡RÉCORD:\\N50 °C!', POP, 3)
for k, n in enumerate(('10', '9', '8')):
    ass += ev(38.6 + k * 1.0, 39.6 + k * 1.0, 'Regla', 'QUEDAN ' + n + ' s', '{\\fscx70\\fscy70\\t(0,120,\\fscx110\\fscy110)\\t(120,250,\\fscx100\\fscy100)\\c&H3C3CFF&}', 3)
ass += ev(49.4, 51.0, 'Regla', '¡QUEDA 1 s!', '{\\fscx70\\fscy70\\t(0,120,\\fscx115\\fscy115)\\c&H3C3CFF&}', 3)
# pregunta final y llamado a suscribirse
pi = T.get('21', {}).get('inicio', 60.95); pf = T.get('21', {}).get('fin', 62.56)
ci = T.get('22', {}).get('inicio', 62.8)
ass += ev(pi, pf + 0.2, 'Top', '¿A QUIÉN MOJARÍAS\\NTÚ PRIMERO?', '{\\fad(150,150)}', 3)
ass += ev(ci, DUR, 'Cta', '¡SUSCRÍBETE\\NPARA VER MÁS!', '{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}', 3)
open(f'{OUT}/subtitulos_es.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = SUB + [(pi, pf + 0.2, '¿A quién mojarías tú primero?'), (ci, DUR, '¡Suscríbete para ver más!')]
items.sort()
open(f'{OUT}/subtitulos_es.srt', 'w', encoding='utf-8').write(''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i, (a, b, tx) in enumerate(items)))
t0 = F0 / FPS
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,eq=gamma=1.03:saturation=1.08,scale=1080:1920:flags=lanczos,unsharp=5:5:0.6,fps=30,"
      f"fade=t=in:st=0:d=0.4,subtitles={OUT}/subtitulos_es.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
audio = ['-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a', '-c:a', 'aac', '-b:a', '192k', '-shortest'] if os.path.exists('audio/mezcla.wav') else ['-an']
cmd = ['ffmpeg', '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC] + audio[:2] + (audio[2:6] if len(audio) > 1 else []) + \
      ['-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '1650k', '-bufsize', '3300k', '-pix_fmt', 'yuv420p'] + \
      (audio[6:] if len(audio) > 1 else ['-an']) + ['-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
