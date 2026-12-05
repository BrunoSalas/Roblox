# post.py — edición de "Everybody goes out partying… except me" (subtítulos en inglés, voces en español)
# uso: python3 post.py tomas/toma2.mkv  -> final/short_final.mp4 + subtitulos_en.ass/.srt
import subprocess, sys, os
SRC = sys.argv[1]; OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 57.4; FPS = 30
F0, FN = map(int, open('marcas.txt').read().split())
CX, CY, CW, CH = map(int, open('crop.txt').read().split())
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
SUB = [(0.25, 1.6, "In this town…"),
       (1.75, 3.35, "everybody goes out partying."),
       (3.5, 4.8, "Except me."),
       (10.3, 12.2, "Who trains at this hour?"),
       (15.6, 17.1, "He beat me here."),
       (23.2, 24.5, "That rhythm…"),
       (24.6, 26.45, "someone who\\Nnever gives up."),
       (31.0, 31.95, "Max?!"),
       (32.0, 33.9, "You were supposed to show up\\Nin ten minutes!"),
       (37.6, 39.35, "…I knew it was a trap."),
       (39.6, 40.7, "No, you didn't."),
       (51.3, 53.4, "In this town, everybody\\Ngoes out partying."),
       (53.5, 54.9, "Even me.")]
SFX = [(7.75, 9.6, "huss… huss… huss…"), (17.6, 19.4, "huss… huss… huss…"), (26.9, 28.55, "HUSS HUSS HUSS"), (48.8, 51.1, "huss… huss… huss…")]
TOP = [(35.0, 36.3, "SURPRISE!"), (35.6, 37.0, "HAPPY SPAWN DAY,\\NMAX!")]
CTA = (55.0, DUR, "SUBSCRIBE\\NFOR MORE!")
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,66,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,2,70,120,560,1
Style: Sfx,Archivo Black,58,&H00C8D2FF,&H00FFFFFF,&H00301010,&H64000000,0,1,0,0,100,100,2,0,1,5,2,8,60,60,420,1
Style: Top,Archivo Black,110,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,3,8,60,60,240,1
Style: Top2,Archivo Black,72,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,1,0,1,7,3,8,60,60,420,1
Style: Cta,Archivo Black,120,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,4,8,60,60,250,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a, b, tx in SUB: ass += "Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in SFX: ass += "Dialogue: 0,%s,%s,Sfx,,0,0,0,,{\\fad(150,200)}%s\n" % (ts(a), ts(b), tx)
ass += "Dialogue: 1,%s,%s,Top,,0,0,0,,{\\fscx40\\fscy40\\t(0,150,\\fscx115\\fscy115)\\t(150,300,\\fscx100\\fscy100)\\fad(0,200)}%s\n" % (ts(TOP[0][0]), ts(TOP[0][1]), TOP[0][2])
ass += "Dialogue: 0,%s,%s,Top2,,0,0,0,,{\\fad(200,250)}%s\n" % (ts(TOP[1][0]), ts(TOP[1][1]), TOP[1][2])
ass += "Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n" % (ts(CTA[0]), ts(CTA[1]), CTA[2])
open(f'{OUT}/subtitulos_en.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = sorted([(a, b, tx.replace('\\N', ' ')) for a, b, tx in SUB + SFX + TOP + [CTA]])
open(f'{OUT}/subtitulos_en.srt', 'w', encoding='utf-8').write(''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i, (a, b, tx) in enumerate(items)))
t0 = F0 / FPS
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,eq=gamma=1.06:saturation=1.06,scale=1080:1920:flags=lanczos,fps=30,"
      f"fade=t=in:st=0:d=0.5,subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
cmd = ['ffmpeg', '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
       '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '3200k', '-bufsize', '6400k', '-pix_fmt', 'yuv420p',
       '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
