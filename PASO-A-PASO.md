# Paso a paso: cómo se hizo "camion-rojo" (primer video del blocky-studio)

Episodio: **"The Red Truck Brings Rules"** — cada lunes un camión rojo cruza el río con una caja que trae una regla nueva
para el pueblo; Max la abre sin leerla entera y el pueblo empieza a caerse a pedazos.
Todo está en `blocky-studio/projects/camion-rojo/`. Todos los comandos se ejecutan **dentro de `blocky-studio/`**.

> Antes de nada: `SETUP.bat` en la raíz del repo (instala la skill, Node, Python y deja la voz lista).

## 1. Título ✋
Claude propone 10 títulos con su premisa y la regla nueva que Max descubre; el usuario elige uno.
Resultado: la premisa del camión rojo (cierra el gancho del Ep. 1, que terminaba con un camión rojo llegando en una barcaza).

## 2. Guion ✋
- `projects/camion-rojo/script.txt` — guion en **español** (Max narra en primera persona, presente).
- `projects/camion-rojo/captions_en.txt` — una línea en **inglés** por cada frase, mismo orden.
- Comprobación: `.venv\Scripts\python scripts\script_check.py projects\camion-rojo\script.txt`
- Termina con una pregunta al público y "¡Suscríbete para ver más!".

## 3. Voz ✋
Voz de Max con Piper (`voz/es_MX-claude-high.onnx`), sin espeak; genera el audio y los tiempos de cada palabra:
```
.venv\Scripts\python tools\narrar.py ..\voz\es_MX-claude-high.onnx projects\camion-rojo\script.txt projects\camion-rojo\audio\narration.wav projects\camion-rojo\words.json
.venv\Scripts\python scripts\voice_check.py projects\camion-rojo\audio\narration.wav projects\camion-rojo\words.json
```
(`set LS=0.9` antes del comando para hablar más rápido; la serie usa 0.88–0.95.)

## 4. Personajes ✋
- `projects/camion-rojo/cast.json` (Max: casco amarillo, hoodie turquesa, pantalón naranja, llave inglesa a la espalda).
- Fichas: **`INSTALAR.bat`** (o `instalar_y_fichas.ps1 camion-rojo`) → `out/camion-rojo_cast.png` y `out/camion-rojo_faces.png`.

## 5. Beats y storyboard ✋
- `projects/camion-rojo/make_story.py` genera `story.json` (historia larga: más de 30 planos).
- `projects/camion-rojo/beats.md` — tabla de beats.
- **`TABLERO.bat`** (o `tablero.ps1 camion-rojo`) → un cuadro por plano en `out/camion-rojo_board/`, en tandas de 17.

## 6. Proyecto final y sonido ✋
- Efectos según `sfx/usage.md`; los del mundo (lluvia, fuego, multitud…) ya están en `sfx/`.
- `projects/camion-rojo/sounds.json` + mezcla:
```
.venv\Scripts\python scripts\mix_audio.py projects\camion-rojo\audio\narration.wav projects\camion-rojo\words.json public\audio\camion-rojo.wav --sounds projects\camion-rojo\sounds.json --sfx-dir sfx
```

## 7. Render y paquete de publicación
- **`RENDER.bat`** (o `render.ps1 camion-rojo`) → `out/camion-rojo.mp4` (~12 min, 4684 cuadros).
- Miniatura: `make_thumb.py` → `thumb.json` → **`MINIATURA.bat`** → `out/camion-rojo_thumb.png`.
- `projects/camion-rojo/publish/publish.txt` — título, alternativas, descripción y hashtags en inglés.

## 8. Revisión de calidad
Puntaje final **70.7** (medido 72.3 × 0.7 + visual 67 × 0.3). Detalle en `lab/reports/camion-rojo.md`.

## 9. Lecciones para el próximo video (`lab/lessons.md`)
1. Render nativo 9:16: `"width": 1080, "height": 1920` en `story.json` (este salió 720×960 con relleno).
2. Más cortes: ~40 por minuto; para 2:30 en español planear unos 90 planos.
3. Cámara más viva: push 0.3 en planos medios/abiertos y whip-in en cada lugar nuevo.
4. Más detalle en plaza y calle (puestos, barriles, banderas, multitud).
5. En `make_story.py` escribir siempre `S("id", at(cue), ...)`.

## Un video nuevo
Pídele a Claude "crea un video de Max" (skill `blocky-3d-story-video`). Crea `projects/epNN-<titulo>/` copiando
`projects/example/`, y los `.bat` (`INSTALAR`, `TABLERO`, `RENDER`, `MINIATURA`) preguntan el nombre del proyecto.
