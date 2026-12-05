# post.py — edición de "When you steal the BIGGEST egg in the server" (subtítulos en inglés quemados)
# uso: python3 post.py toma.mkv F0 CX CY CW CH   -> final/short_final.mp4 + subtitulos_en.ass/.srt
import subprocess, sys, re, os, json
SRC = sys.argv[1]; F0 = int(sys.argv[2]); CX, CY, CW, CH = map(int, sys.argv[3:7])
OUT = 'final'; os.makedirs(OUT, exist_ok=True)
DUR = 47.6; FPS = 30
def ts(t): return '%d:%02d:%05.2f' % (int(t // 3600), int(t % 3600 // 60), t % 60)
G = json.load(open('guion.json', encoding='utf-8'))
SUB = []
for L in G['lineas']:
    if L['id'] in (7, 8): continue  # van como pregunta y llamado grandes
    a = L['inicio']; b = a + L['max'] + 0.35
    SUB.append((a, b, L['texto_en']))
TOP = [(0.2, 3.3, "WHEN YOU STEAL\\NTHE BIGGEST EGG\\NIN THE SERVER")]
ASK = (43.2, 45.3, "Would YOU\\Nadmit it?")
CTA = (45.3, DUR, "SUBSCRIBE\\NFOR MORE!")
ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Archivo Black,78,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,6,2,2,70,120,560,1
Style: Top,Archivo Black,92,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,8,3,8,60,60,240,1
Style: Cta,Archivo Black,118,&H0033D7FF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,4,8,60,60,250,1
Style: Ask,Archivo Black,100,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,7,3,8,80,80,230,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for a, b, tx in TOP: ass += "Dialogue: 0,%s,%s,Top,,0,0,0,,{\\fad(80,250)}%s\n" % (ts(a), ts(b), tx)
for a, b, tx in SUB: ass += "Dialogue: 0,%s,%s,Sub,,0,0,0,,{\\fad(60,60)}%s\n" % (ts(a), ts(b), tx)
ass += "Dialogue: 0,%s,%s,Ask,,0,0,0,,{\\fad(250,0)}%s\n" % (ts(ASK[0]), ts(ASK[1]), ASK[2])
ass += "Dialogue: 0,%s,%s,Cta,,0,0,0,,{\\fscx40\\fscy40\\t(0,180,\\fscx115\\fscy115)\\t(180,320,\\fscx100\\fscy100)}%s\n" % (ts(CTA[0]), ts(CTA[1]), CTA[2])
open(f'{OUT}/subtitulos_en.ass', 'w', encoding='utf-8').write(ass)
def st(t): return '%02d:%02d:%02d,%03d' % (int(t // 3600), int(t % 3600 // 60), int(t % 60), int(round((t % 1) * 1000)) % 1000)
items = sorted([(a, b, re.sub(r'\{[^}]*\}', '', tx).replace('\\N', ' ')) for a, b, tx in TOP + SUB + [ASK, CTA]])
srt = ''.join(f"{i + 1}\n{st(a)} --> {st(b)}\n{tx}\n\n" for i, (a, b, tx) in enumerate(items))
open(f'{OUT}/subtitulos_en.srt', 'w', encoding='utf-8').write(srt)
t0 = F0 / FPS
vf = (f"crop={CW}:{CH}:{CX}:{CY},transpose=2,eq=gamma=1.05:saturation=1.08,scale=1080:1920:flags=lanczos,fps=30,"
      f"subtitles={OUT}/subtitulos_en.ass,fade=t=out:st={DUR - 0.6}:d=0.6")
cmd = ['ffmpeg', '-y', '-v', 'error', '-ss', f'{t0:.4f}', '-t', str(DUR), '-i', SRC, '-i', 'audio/mezcla.wav', '-map', '0:v', '-map', '1:a',
       '-vf', vf, '-c:v', 'libx264', '-preset', 'medium', '-crf', '21', '-maxrate', '3200k', '-bufsize', '6400k', '-pix_fmt', 'yuv420p',
       '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{OUT}/short_final.mp4']
subprocess.run(cmd, check=True)
print('listo', f'{OUT}/short_final.mp4', os.path.getsize(f'{OUT}/short_final.mp4') // 1024, 'KB')
