# post.py — edición de "Detective Max: ¿Quién se comió la última pizza?"
# uso: python3 post.py tomas/<toma>.mkv   -> final/short_final.mp4 + subtítulos (ASS quemado + SRT)
import subprocess, sys, re, os, numpy as np
FF = 'ffmpeg'; SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 49.0; FPS = 30
small = subprocess.run([FF, '-v', 'error', '-i', SRC, '-vf', 'fps=30,scale=96:54', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
fr = np.frombuffer(small, np.uint8).reshape(-1, 54, 96, 3).astype(int)
c = fr[:, 12:26, 40:56]
gi = np.where(((c[..., 1] > 200) & (c[..., 0] < 60) & (c[..., 2] < 60)).mean((1, 2)) > 0.8)[0]
F0 = gi[-1] + 1
full = subprocess.run([FF, '-v', 'error', '-ss', str((gi[-1] - 2) / FPS), '-i', SRC, '-frames:v', '1', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
g = np.frombuffer(full, np.uint8).reshape(1080, 1920, 3).astype(int)
ys, xs = np.where((g[..., 1] > 200) & (g[..., 0] < 70) & (g[..., 2] < 70))
x0, y0, vw, vh = xs.min(), ys.min(), xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
CH = vh - 8; CW = min(int(round(CH / 0.5625)), vw); CW -= CW % 2; CH -= CH % 2
CX = x0 + (vw - CW) // 2; CY = y0 + 4
print('F0', F0, 'recorte', CX, CY, CW, CH)
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
SUB = [(0.45, 2.0, "WHO ATE THE LAST SLICE?!"),
       (2.7, 4.6, "Nobody leaves this house."),
       (9.5, 11.6, "Where were you at 8:15?"),
       (11.85, 13.3, "I got here two minutes ago!"),
       (13.9, 16.5, "Exactly what a guilty person would say."),
       (18.65, 21.2, "Your shoes… smell like cheese."),
       (21.35, 22.2, "They're brand new!"),
       (22.35, 24.5, "New… and cheesy."),
       (25.35, 26.85, "Uh… Max, your scarf—"),
       (26.85, 28.1, "Silence in the room!"),
       (28.9, 30.8, "The culprit was hungry…"),
       (31.3, 33.2, "Had access to the kitchen…"),
       (33.6, 34.6, "And has…"),
       (41.0, 42.35, "Case closed.")]
TOP = [(0.0, 2.2, "DETECTIVE MAX"), (5.15, 6.85, "CASE #001:\\NTHE LAST SLICE")]
RED = [(34.73, 36.0, "A GUILTY FACE!")]
ASK = (44.0, 46.5, "Did you spot\\Nthe clues? 🔍".replace(' 🔍', ''))
CTA = (46.5, DUR, "SUBSCRIBE\\NFOR MORE!")
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,74,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,6,2,2,90,170,560,1
Style: Top,Archivo Black,104,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,8,3,8,70,70,250,1
Style: Red,Archivo Black,118,&H003030FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,3,2,70,70,560,1
Style: Cta,Archivo Black,130,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,4,5,70,70,0,1
Style: Ask,Archivo Black,96,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,7,3,5,80,80,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a, b, tx in TOP: ass += "Dialogue: 0,%s,%s,Top,,0,0,0,,{\\fscx130\\fscy130\\t(0,150,\\fscx100\\fscy100)\\fad(0,200)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in RED: ass += "Dialogue: 0,%s,%s,Red,,0,0,0,,{\\fscx150\\fscy150\\t(0,140,\\fscx100\\fscy100)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in SUB: ass += "Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n" % (ts(a), ts(b), tx)
ass += "Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(200,100)}%s\n" % (ts(ASK[0]), ts(ASK[1]), ASK[2])
ass += "Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n" % (ts(CTA[0]), ts(CTA[1]), CTA[2])
open(f'{OUT}/subtitulos_en.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = sorted(TOP + RED + SUB + [ASK, CTA])
open(f'{OUT}/subtitulos_en.srt', 'w', encoding='utf-8').write(''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx.replace(chr(92) + 'N', ' ')}\n\n" for i, (a, b, tx) in enumerate(items)))
t0 = F0 / FPS
noir = "between(t,4.8,36.4)"
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,scale=1080:1920:flags=lanczos,fps=30,"
      f"vignette=angle=PI/4.2:enable='{noir}',noise=alls=10:allf=t:enable='{noir}',"
      f"eq=brightness=0.06:enable='between(t,36.4,36.55)',"
      f"subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
subprocess.run([FF, '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
                '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-maxrate', '3600k', '-bufsize', '7200k', '-pix_fmt', 'yuv420p',
                '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4'], check=True)
print('listo', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
