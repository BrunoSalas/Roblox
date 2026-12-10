# Miniatura 9:16 (2160x3840): pose propia de Max en la banca con su único corazón (no es un cuadro del video)
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
import numpy as np, glob, sys
W, H = 2160, 3840
im = Image.open(sys.argv[1]).convert('RGB').resize((W, H), Image.LANCZOS)
im = im.filter(ImageFilter.UnsharpMask(radius=4, percent=90, threshold=2))
im = ImageEnhance.Contrast(im).enhance(1.08); im = ImageEnhance.Color(im).enhance(1.12)
yy, xx = np.mgrid[0:H, 0:W]
r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H * 0.55) / (H / 2)) ** 2)
vig = np.clip(1 - 0.4 * np.clip(r - 0.55, 0, 1.2), 0, 1)
im = Image.fromarray((np.asarray(im).astype(float) * vig[..., None]).astype(np.uint8))
d = ImageDraw.Draw(im)
# corazón grande dibujado (el único corazón de Max), con borde negro
def corazon(cx, cy, s, col, borde=0, bcol=(0, 0, 0)):
    pts = []
    for t in np.linspace(0, 2 * np.pi, 400):
        x = 16 * np.sin(t) ** 3
        y = 13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t)
        pts.append((cx + x * s / 32, cy - y * s / 32))
    if borde: d.polygon(pts, fill=bcol); pts2 = [(cx + (x - cx) * (1 - borde / s), cy + (y - cy) * (1 - borde / s)) for x, y in pts]; d.polygon(pts2, fill=col)
    else: d.polygon(pts, fill=col)
glow = Image.new('L', (W, H), 0); gd = ImageDraw.Draw(glow)
gd.ellipse((1080 - 560, 1330 - 520, 1080 + 560, 1330 + 520), fill=170)
glow = glow.filter(ImageFilter.GaussianBlur(120))
im = Image.composite(Image.new('RGB', (W, H), (255, 120, 150)), im, glow.point(lambda v: int(v * 0.55)))
d = ImageDraw.Draw(im)
corazon(1080, 1330, 820, (255, 59, 92), 60)
ruta = glob.glob('/usr/share/fonts/**/ArchivoBlack*.ttf', recursive=True)[0]
f1 = ImageFont.truetype(ruta, 300); f2 = ImageFont.truetype(ruta, 380)
bb = d.textbbox((0, 0), "1", font=f2); d.text((1080 - (bb[2] - bb[0]) / 2 - bb[0], 1290 - (bb[3] - bb[1]) / 2 - bb[1]), "1", font=f2, fill=(255, 255, 255), stroke_width=22, stroke_fill=(0, 0, 0))
for i, (tx, col) in enumerate([("SOLO TENGO", (255, 255, 255)), ("UNA VIDA", (255, 214, 51))]):
    bb = d.textbbox((0, 0), tx, font=f1)
    d.text(((W - (bb[2] - bb[0])) // 2 - bb[0], 220 + i * 360), tx, font=f1, fill=col, stroke_width=24, stroke_fill=(0, 0, 0))
im.save('final/miniatura.jpg', quality=90, optimize=True)
print(im.size)
