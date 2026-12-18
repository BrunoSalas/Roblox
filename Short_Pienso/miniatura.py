# Miniatura 9:16 (2160x3840): pose propia (Leo con el sombrero puesto, sonriendo aunque lo odia), no es un cuadro del video
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
import numpy as np, glob, sys
W, H = 2160, 3840
im = Image.open(sys.argv[1]).convert('RGB').resize((W, H), Image.LANCZOS)
im = im.filter(ImageFilter.UnsharpMask(radius=4, percent=90, threshold=2))
im = ImageEnhance.Contrast(im).enhance(1.08); im = ImageEnhance.Color(im).enhance(1.15)
yy, xx = np.mgrid[0:H, 0:W]
r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H * 0.55) / (H / 2)) ** 2)
vig = np.clip(1 - 0.4 * np.clip(r - 0.55, 0, 1.2), 0, 1)
im = Image.fromarray((np.asarray(im).astype(float) * vig[..., None]).astype(np.uint8))
d = ImageDraw.Draw(im)
ruta = glob.glob('/usr/share/fonts/**/ArchivoBlack*.ttf', recursive=True)[0]
def centro(tx, tam, y, col, sw=26):
    f = ImageFont.truetype(ruta, tam); bb = d.textbbox((0, 0), tx, font=f, stroke_width=sw)
    d.text(((W - (bb[2] - bb[0])) // 2 - bb[0], y), tx, font=f, fill=col, stroke_width=sw, stroke_fill=(0, 0, 0))
centro("SONRÍE...", 250, 170, (255, 255, 255))
centro("PERO LO ODIA", 230, 520, (255, 70, 80))
im.save('final/miniatura.jpg', quality=90, optimize=True)
print(im.size)
