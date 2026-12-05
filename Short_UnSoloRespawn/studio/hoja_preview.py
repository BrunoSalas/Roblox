# Hoja de contacto de una captura de PREVIEW (un plano cada SEG segundos tras el verde).
# uso: python hoja_preview.py video.mp4 primer_plano salida.jpg [SEG]
import sys, subprocess, numpy as np, imageio_ffmpeg
from PIL import Image, ImageDraw
FF = imageio_ffmpeg.get_ffmpeg_exe()
SRC, P0, OUT = sys.argv[1], int(sys.argv[2]), sys.argv[3]
SEG = float(sys.argv[4]) if len(sys.argv) > 4 else 1.0
info = subprocess.run([FF, '-i', SRC], capture_output=True, text=True, errors='ignore').stderr
import re
W, H = map(int, re.search(r'Video:.*?(\d{3,5})x(\d{3,5})', info).groups())
raw = subprocess.run([FF, '-v', 'error', '-i', SRC, '-vf', 'fps=30', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
fr = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)
c = fr[:, H // 3:2 * H // 3, W // 3:2 * W // 3].astype(int)
green = ((c[..., 1] > 200) & (c[..., 0] < 70) & (c[..., 2] < 70)).mean((1, 2)) > 0.8
gi = np.where(green)[0]
f0 = gi[-1] + 1 if len(gi) else 0
n = int((len(fr) - f0) / 30 / SEG)
tiles = []
cw = int(H / 0.5625)
for i in range(n):
    k = f0 + int((i * SEG + SEG * 0.7) * 30)
    if k >= len(fr): break
    im = Image.fromarray(fr[k])
    x0 = (W - cw) // 2
    im = im.crop((x0, 0, x0 + cw, H)).transpose(Image.Transpose.ROTATE_90).resize((216, 384))
    d = ImageDraw.Draw(im); d.rectangle((0, 0, 34, 18), fill=(0, 0, 0)); d.text((3, 3), str(P0 + i), fill=(255, 255, 0))
    tiles.append(im)
cols = 10
rows = (len(tiles) + cols - 1) // cols
sheet = Image.new('RGB', (cols * 216, rows * 384), (30, 30, 30))
for i, t in enumerate(tiles): sheet.paste(t, ((i % cols) * 216, (i // cols) * 384))
sheet.save(OUT, quality=85)
print('verde hasta', f0, 'planos', len(tiles))
