# post.py — edición de "Un solo respawn" (Windows, ffmpeg de imageio-ffmpeg), subtítulos en español
# uso: python post.py "tomas/<toma>.mkv"   -> final/short_final.mp4 + subtitulos_es.ass/.srt
import subprocess, sys, re, os, numpy as np, imageio_ffmpeg
FF = imageio_ffmpeg.get_ffmpeg_exe()
SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 57.5; FPS = 30
info = subprocess.run([FF, '-i', SRC], capture_output=True, text=True, errors='ignore').stderr
W, H = map(int, re.search(r'Video:.*?(\d{3,5})x(\d{3,5})', info).groups())
small = subprocess.run([FF, '-v', 'error', '-i', SRC, '-vf', 'fps=30,scale=96:54', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
fr = np.frombuffer(small, np.uint8).reshape(-1, 54, 96, 3).astype(int)
c = fr[:, 12:26, 40:56]
green = ((c[..., 1] > 200) & (c[..., 0] < 60) & (c[..., 2] < 60)).mean((1, 2)) > 0.8
gi = np.where(green)[0]; F0 = gi[-1] + 1
print('W,H', W, H, 'verde', gi[0], gi[-1], 'F0', F0, 'cuadros', len(fr))
full = subprocess.run([FF, '-v', 'error', '-ss', str((gi[-1] - 2) / FPS), '-i', SRC, '-frames:v', '1', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
g = np.frombuffer(full, np.uint8).reshape(H, W, 3).astype(int)
m = (g[..., 1] > 200) & (g[..., 0] < 70) & (g[..., 2] < 70)
ys, xs = np.where(m); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
vh = y1 - y0 + 1; vw = x1 - x0 + 1
CH = vh - 62; CW = int(round(CH / 0.5625)); CW = min(CW, vw); CW -= CW % 2; CH -= CH % 2
CX = x0 + (vw - CW) // 2; CY = y0 + 58
print('vista', x0, y0, vw, vh, 'recorte', CX, CY, CW, CH)
# ---------- subtítulos (ASS 1080x1920) ----------
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
SUB = [(3.15, 4.85, "Yo tengo infinitos."),
       (5.0, 6.9, "Aquí cada vecino lleva\\Nsu número en la cabeza:"),
       (6.9, 8.35, "un uno."),
       (8.45, 10.4, "Por eso nadie corre,\\Nnadie salta,"),
       (10.4, 13.6, "y el trampolín del parque\\Nestá cerrado desde siempre."),
       (13.75, 15.6, "La Abuela Tuca\\Nusa tres cascos."),
       (15.6, 17.65, "El Cartero reparte\\Na dos por hora."),
       (17.8, 19.9, "Y a mí, que me caigo\\Nveinte veces al día,"),
       (19.9, 22.3, "me miran como si\\Nhiciera trampa."),
       (22.4, 25.0, "¡Respawn y otra vez!...\\Ny nadie aplaude."),
       (25.3, 27.9, "Hasta que un día, el Alcalde\\Norganiza la fiesta del pueblo"),
       (27.9, 29.85, "en el puente viejo."),
       (30.0, 32.75, "Todos celebran.\\NSolo yo escucho que cruje."),
       (32.9, 35.1, "¡Crac! Se rompe.\\NTodos quedan colgando."),
       (35.1, 37.95, "Si caen, se acabó\\Nsu único respawn."),
       (38.1, 40.65, "Corro al trampolín...\\Nme tropiezo, me desarmo."),
       (40.8, 42.1, "¡Respawn y otra vez!"),
       (42.3, 43.6, "Lo empujo justo debajo."),
       (43.6, 45.8, "Uno a uno, se sueltan...\\Ny rebotan."),
       (46.0, 48.0, "Esa noche, el pueblo\\Ncon un solo respawn..."),
       (48.0, 49.75, "...saltó por primera vez."),
       (49.9, 52.4, "Pero esta mañana,\\Nmi número dice... uno.")]
TOP = [(0.3, 3.0, "EN ESTE PUEBLO,\\NTODOS TIENEN\\NUN SOLO RESPAWN"),
       (42.6, 45.8, "REGLA: CAER\\NESTÁ BIEN SI\\NALGUIEN TE ATRAPA")]
ASK = (52.8, 54.9, "¿Qué harías tú\\Ncon un solo\\Nrespawn?")
CTA = (55.0, DUR, "¡SUSCRÍBETE\\NPARA VER MÁS!")   # voz v17 "¡Suscríbete para ver más!" (55.0)
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Arial Black,64,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,6,2,2,70,120,560,1
Style: Top,Arial Black,96,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,8,3,8,60,60,240,1
Style: Cta,Arial Black,120,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,2,0,1,9,4,8,60,60,250,1
Style: Ask,Arial Black,100,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,1,0,0,0,100,100,0,0,1,7,3,8,80,80,230,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a, b, tx in TOP: ass += "Dialogue: 0,%s,%s,Top,,0,0,0,,{\\fad(80,250)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in SUB: ass += "Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n" % (ts(a), ts(b), tx)
ass += "Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(250,0)}%s\n" % (ts(ASK[0]), ts(ASK[1]), ASK[2])
ass += "Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n" % (ts(CTA[0]), ts(CTA[1]), CTA[2])
open(f'{OUT}/subtitulos_es.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = sorted([(a, b, tx.replace('\\N', ' ')) for a, b, tx in TOP + SUB + [ASK, CTA]])
srt = ''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i, (a, b, tx) in enumerate(items))
open(f'{OUT}/subtitulos_es.srt', 'w', encoding='utf-8').write(srt)
# ---------- render ----------
t0 = F0 / FPS
vf = f"crop={CW}:{CH}:{CX}:{CY},transpose=2,eq=gamma=1.1:saturation=1.08,scale=1080:1920:flags=lanczos,fps=30,subtitles={OUT}/subtitulos_es.ass,fade=t=out:st={DUR - 0.6}:d=0.6"
cmd = [FF, '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
       '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '3200k', '-bufsize', '6400k', '-pix_fmt', 'yuv420p',
       '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', f'{OUT}/short_final.mp4', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
