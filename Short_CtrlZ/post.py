# post.py — edición de "Cuando tienes Ctrl+Z en la vida real"
# uso: python3 post.py tomas/<toma>.mkv   -> final/short_final.mp4 + subtítulos (ASS quemado + SRT)
import subprocess, sys, re, os, numpy as np
FF = 'ffmpeg'
SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 60.0; FPS = 30
info = subprocess.run([FF, '-i', SRC], capture_output=True, text=True, errors='ignore').stderr
W, H = map(int, re.search(r'Video:.*?(\d{3,5})x(\d{3,5})', info).groups())
small = subprocess.run([FF, '-v', 'error', '-i', SRC, '-vf', 'fps=30,scale=96:54', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
fr = np.frombuffer(small, np.uint8).reshape(-1, 54, 96, 3).astype(int)
c = fr[:, 12:26, 40:56]
green = ((c[..., 1] > 200) & (c[..., 0] < 60) & (c[..., 2] < 60)).mean((1, 2)) > 0.8
gi = np.where(green)[0]
F0 = gi[-1] + 1
black = (c.sum(3) < 30).mean((1, 2)) > 0.9
bi = np.where(black & (np.arange(len(black)) > F0 + 100))[0]
FN = bi[0] if len(bi) else F0 + int(DUR * FPS)
print('W,H', W, H, 'verde', gi[0], gi[-1], 'F0', F0, 'FN', FN, 'dur', (FN - F0) / FPS)
full = subprocess.run([FF, '-v', 'error', '-ss', str((gi[-1] - 2) / FPS), '-i', SRC, '-frames:v', '1', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
g = np.frombuffer(full, np.uint8).reshape(H, W, 3).astype(int)
m = (g[..., 1] > 200) & (g[..., 0] < 70) & (g[..., 2] < 70)
ys, xs = np.where(m); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
vh = y1 - y0 + 1; vw = x1 - x0 + 1
CH = vh - 8; CW = int(round(CH / 0.5625)); CW = min(CW, vw); CW -= CW % 2; CH -= CH % 2
CX = x0 + (vw - CW) // 2; CY = y0 + 4
print('vista', x0, y0, vw, vh, 'recorte', CX, CY, CW, CH)
# ---------- subtítulos ----------
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
SUB = [(1.3, 3.9, "Ctrl+Z…? Does this undo stuff?"),
       (5.0, 7.1, "New neighbor. First impression."),
       (7.1, 9.2, "It has to be perfect."),
       (9.6, 10.4, "Hey!"),
       (11.6, 12.5, "My glasses!"),
       (15.0, 16.6, "Hey… welcome."),
       (19.0, 20.4, "Welcome to the neighborhood."),
       (21.7, 23.2, "…Have we met before?"),
       (23.6, 24.3, "…No."),
       (35.2, 37.0, "Welcome to the neighborhood, neighbor."),
       (38.6, 41.0, "Bro… that was a great welcome."),
       (45.6, 47.2, "…Why are there three trucks?"),
       (50.6, 52.1, "…Welcome to the neighborhood."),
       (53.0, 54.1, "I like you.")]
TOP = [(0.0, 2.5, "WHEN YOU GET CTRL+Z\\NIN REAL LIFE"),
       (13.0, 13.9, "UNDO #1"), (17.6, 18.5, "UNDO #2"), (24.4, 25.05, "UNDO #3"),
       (25.1, 26.1, "UNDO #4"), (27.3, 28.2, "UNDO #9"), (29.5, 30.4, "UNDO #17"), (31.7, 32.6, "UNDO #26"),
       (34.0, 35.1, "UNDO #27"), (56.2, 58.0, "MAX & LEO — DAY 1")]
RED = [(47.8, 49.4, "UNDO FAILED")]
ASK = (56.6, 58.0, "What would YOU undo?")
CTA = (58.0, DUR, "SUBSCRIBE\\NFOR MORE!")
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,78,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,6,2,2,90,170,560,1
Style: Top,Archivo Black,104,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,8,3,8,70,70,250,1
Style: Red,Archivo Black,120,&H003030FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,3,8,70,70,300,1
Style: Cta,Archivo Black,130,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,4,5,70,70,0,1
Style: Ask,Archivo Black,96,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,7,3,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a, b, tx in TOP:
    efx = "{\\fad(60,150)}" if not tx.startswith("UNDO") else "{\\fscx130\\fscy130\\t(0,120,\\fscx100\\fscy100)\\fad(0,120)}"
    ass += "Dialogue: 0,%s,%s,Top,,0,0,0,,%s%s\n" % (ts(a), ts(b), efx, tx)
for a, b, tx in RED: ass += "Dialogue: 0,%s,%s,Red,,0,0,0,,{\\fscx140\\fscy140\\t(0,150,\\fscx100\\fscy100)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in SUB: ass += "Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n" % (ts(a), ts(b), tx)
ass += "Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(200,0)}%s\n" % (ts(ASK[0]), ts(ASK[1]), ASK[2])
ass += "Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n" % (ts(CTA[0]), ts(CTA[1]), CTA[2])
open(f'{OUT}/subtitulos_en.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = sorted(TOP + RED + SUB + [ASK, CTA])
srt = ''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx.replace(chr(92) + 'N', ' ')}\n\n" for i, (a, b, tx) in enumerate(items))
open(f'{OUT}/subtitulos_en.srt', 'w', encoding='utf-8').write(srt)
# ---------- glitch en cada Ctrl+Z ----------
GL = [(13.0, 13.45), (17.6, 18.05), (24.4, 24.85), (25.05, 25.3), (27.25, 27.5), (29.45, 29.7), (31.65, 31.9), (34.0, 34.5), (47.8, 48.15)]
en = '+'.join(f'between(t,{a},{b})' for a, b in GL)
t0 = F0 / FPS
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,fps=30,"
      f"rgbashift=rh=-14:bh=14:gv=6:enable='{en}',noise=alls=38:allf=t:enable='{en}',"
      f"subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
cmd = [FF, '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
       '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '2900k', '-bufsize', '5800k', '-pix_fmt', 'yuv420p',
       '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', f'{OUT}/short_final.mp4', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
