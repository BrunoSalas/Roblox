# Miniatura 9:16 (2160x3840): pose propia (Max asustado con su nombre delator y Leo con el sombrero), no es un cuadro del video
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
fr = glob.glob('/usr/share/fonts/**/*Fredoka*.ttf', recursive=True)
def centrado(tx, f, y, col, sw, x0=None):
    bb = d.textbbox((0, 0), tx, font=f, stroke_width=sw)
    x = (W - (bb[2] - bb[0])) // 2 - bb[0] if x0 is None else x0
    d.text((x, y), tx, font=f, fill=col, stroke_width=sw, stroke_fill=(0, 0, 0))
    return bb
# el nombre de Max completo (en el video sale cortado por el encuadre de la pose)
d.rounded_rectangle((-60, 1290, 1300, 1720), 60, fill=(20, 20, 30))
fn = ImageFont.truetype(fr[0] if fr else ruta, 122)
centrado("Max (le mintió", fn, 1340, (255, 70, 80), 10, 70)
centrado("a Leo DOS veces)", fn, 1520, (255, 70, 80), 10, 70)
for i, (tx, tam, col) in enumerate([("¡SU NOMBRE", 280, (255, 255, 255)), ("LO DELATÓ!", 280, (255, 214, 60))]):
    centrado(tx, ImageFont.truetype(ruta, tam), 170 if i == 0 else 500, col, 26)
im.save('final/miniatura.jpg', quality=90, optimize=True)
print(im.size)
