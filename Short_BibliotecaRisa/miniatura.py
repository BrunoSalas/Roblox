# Miniatura 2160x3840 desde la captura de Studio (vista girada 90°: derecha = arriba)
import sys
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageFilter
src = Image.open(sys.argv[1]).convert('RGB')
img = src.rotate(90, expand=True)              # derecha de la ventana -> arriba
w, h = img.size                                # ~841 x 1914
cw = w; ch = int(round(cw * 16 / 9))
y0 = max(0, (h - ch) // 2 - 60)
img = img.crop((0, y0, cw, y0 + ch)).resize((2160, 3840), Image.LANCZOS)
img = img.filter(ImageFilter.UnsharpMask(radius=3, percent=60, threshold=2))
img = ImageEnhance.Color(img).enhance(1.15)
img = ImageEnhance.Contrast(img).enhance(1.08)
d = ImageDraw.Draw(img)
F = 'C:/Windows/Fonts/ariblk.ttf'
def texto(tx, y, size, fill, stroke=26):
    f = ImageFont.truetype(F, size)
    bw = d.textlength(tx, font=f)
    while bw > 2000:
        size -= 10; f = ImageFont.truetype(F, size); bw = d.textlength(tx, font=f)
    d.text(((2160 - bw) / 2, y), tx, font=f, fill=fill, stroke_width=stroke, stroke_fill=(0, 0, 0))
texto('¡NO TE RÍAS!', 170, 300, (255, 215, 50))
texto('NIVEL DE RISA: 99%', 560, 170, (255, 70, 60), 18)
img.save('final/miniatura.jpg', quality=90, optimize=True)
print(img.size)
