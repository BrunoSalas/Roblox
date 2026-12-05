# Miniatura 9:16 (2160x3840) de "Everybody goes out partying… except me": Max solo en azul | la fiesta en ámbar
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance, ImageChops
import numpy as np
W, H = 2160, 3840
a = Image.open('hoja/mini_a.png').convert('RGB')   # Max en la ventana
b = Image.open('hoja/mini_b.png').convert('RGB')   # casa de la fiesta
def llenar(im, cx_frac, zoom=1.0):
    s = H / im.height * zoom
    im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
    x0 = int(im.width * cx_frac - W / 2); x0 = max(0, min(im.width - W, x0))
    y0 = (im.height - H) // 2
    return im.crop((x0, y0, x0 + W, y0 + H))
sm = H / a.height * 0.98
aa = a.resize((int(a.width * sm), int(a.height * sm)), Image.LANCZOS)
maxi = Image.new('RGB', (W, H), (18, 26, 70))
maxi.paste(aa, (-330, H - aa.height))
fiesta = llenar(b, 0.62, 1.3)
# leve tinte: azul frío para Max, ámbar para la fiesta
maxi = Image.blend(maxi, Image.new('RGB', (W, H), (40, 70, 170)), 0.12)
fiesta = ImageEnhance.Color(fiesta).enhance(1.15)
# máscara diagonal: la fiesta ocupa la parte derecha
m = Image.new('L', (W, H), 0)
ImageDraw.Draw(m).polygon([(1780, 0), (W, 0), (W, H), (1380, H)], fill=255)
m = m.filter(ImageFilter.GaussianBlur(6))
im = Image.composite(fiesta, maxi, m)
# borde cálido en el corte (resplandor)
g = Image.new('L', (W, H), 0)
ImageDraw.Draw(g).line([(1780, 0), (1380, H)], fill=255, width=26)
g = g.filter(ImageFilter.GaussianBlur(30))
glow = Image.new('RGB', (W, H), (255, 190, 90))
im = Image.composite(glow, im, g.point(lambda v: int(v * 0.85)))
# nitidez, contraste, viñeta
im = im.filter(ImageFilter.UnsharpMask(radius=4, percent=90, threshold=2))
im = ImageEnhance.Contrast(im).enhance(1.08); im = ImageEnhance.Color(im).enhance(1.08)
yy, xx = np.mgrid[0:H, 0:W]
r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H * 0.45) / (H / 2)) ** 2)
vig = np.clip(1 - 0.38 * np.clip(r - 0.55, 0, 1.2), 0, 1)
im = Image.fromarray((np.asarray(im).astype(float) * vig[..., None]).astype(np.uint8))
# texto (tercio superior)
d = ImageDraw.Draw(im)
f = ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/archivoblack/ArchivoBlack-Regular.ttf', 300) if False else None
import glob
ruta = [p for p in glob.glob('/usr/share/fonts/**/ArchivoBlack*.ttf', recursive=True)][0]
f = ImageFont.truetype(ruta, 330)
for i, (tx, col) in enumerate([("HUSS HUSS", (255, 255, 255)), ("HUSS?", (255, 214, 51))]):
    bb = d.textbbox((0, 0), tx, font=f)
    x = (W - (bb[2] - bb[0])) // 2; y = 230 + i * 380
    d.text((x, y), tx, font=f, fill=col, stroke_width=26, stroke_fill=(0, 0, 0))
im.save('final/miniatura.jpg', quality=90, optimize=True)
