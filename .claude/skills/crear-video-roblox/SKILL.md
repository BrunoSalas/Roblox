---
name: "crear-video-roblox"
description: "Úsala cuando el usuario diga \"crear un video\" (o pida un short de Roblox): pide la idea o el guion, arma la historia alrededor de Max, reutiliza la biblioteca de la serie en Roblox Studio, graba con OBS y entrega un 9:16 con subtítulos en inglés. Si el mensaje dice \"setting\", solo configura Studio, OBS y las apps del video."
---

# Crear un video (short de Roblox 9:16, serie de Max)

Flujo para producir un short vertical en Roblox Studio partiendo de la **biblioteca de la serie**: guion → planos → ajustar escena → prueba → grabar con OBS (Claude maneja la PC: "opción 2") → edición con subtítulos en inglés quemados. Regla de oro: **no construir desde cero lo que ya está en la biblioteca**.

## Modo "setting" (solo configurar)

Si el mensaje del usuario contiene la palabra **"setting"**, NO se hace video: no pidas idea ni guion, no armes historia, no grabes ni edites. Solo toma el control de la PC para dejar listas las apps del flujo:

1. Computer use: `computer_resolve_access` → `computer_request_access` para Roblox Studio, OBS Studio, Explorador de archivos y cualquier otra app que use el video. Pide una vez: no usar el mouse y que la pantalla no se apague.
2. **Roblox Studio:** ábrelo, verifica que `Biblioteca\SerieMax_Base.rbxl` abre bien, que la barra de comandos y la Salida están disponibles y que el Studio MCP (si existe) responde. Ajusta solo lo que el usuario pida o lo que falte para el flujo.
3. **OBS:** verifica o crea el perfil **"Shorts Roblox"** (1920x1080, 30 FPS, .mkv, alta calidad) y la escena **"Roblox Studio"** con la fuente "Studio Ventana" (captura de ventana, sin cursor, ajustada a pantalla, sin recorte). Perfil nuevo con Perfil → Duplicar. Modo seguro → "Ejecutar normalmente".
4. **Otras apps** (Blender, editor, carpetas): solo las que el usuario nombre o que el flujo necesite; revisa que abren y que su configuración coincide con este documento.
5. Pregunta antes de cambiar una configuración que ya existe y que no esté descrita aquí, de borrar algo o de iniciar sesión en una cuenta.
6. `release_lock` al terminar y resumen corto: qué se revisó, qué se cambió, qué falta.

Si en el mismo mensaje también pide "crear un video", primero haz el setting y luego pregunta si sigue con el video.

- **Carpeta:** `C:\Users\salas\Documents\Repositorios\Roblox`. Episodio en `EpisodioNN_<titulo-corto>\` con `guion.json`, `planos.json`, `studio\`, `tomas\`, `final\`, `post.py`.
- **Público:** general (no solo niños). Se vale romance, celos, chismes, rupturas y humor más adulto al estilo de los virales de Brookhaven. Límites: nada sexual, sin gore ni violencia real, sin pedir datos personales ni enlaces externos, y dentro de las normas de Roblox, YouTube y TikTok.
- **Duración:** 20 s, 60 s (por defecto) o completo (2:00–2:45).

## Biblioteca de la serie (empezar SIEMPRE aquí)

`Roblox\Biblioteca\`:
- `SerieMax_Base.rbxl` — pueblo Bloquetón completo (isla de Terrain con césped a y=0, 15 casas, escuela, panadería, casa de la Abuela Tuca con porche y mecedora, escenario, camino, faroles, árboles, puestos, huerto, montañas de horizonte), luz de tarde ajustada (LightingStyle Realistic), `ServerStorage.Reparto` (Max, AbuelaTuca, Panadera, Cartero, Alcalde, NinoTecho, Vecino1–8), `ReplicatedStorage.Ep01` (módulos **Caras** y **Planos**, RemoteEvents Listo/Cue) y los scripts Director/Cámara del Ep. 1.
- `Scripts\`: `Director_plantilla.lua`, `Camara_plantilla.lua`, `Caras.lua`, `Planos_ejemplo.lua`, `post_plantilla.py`, `utilidades_studio.lua` (bloques listos: parche con checksum, altura del suelo, bajar césped a y=0, detector de solapes, cámara de edición).
- `Modelos\` — .rbxm exportados cuando existan.

Al terminar: guarda scripts nuevos en `Scripts\` y, si el lugar mejoró algo reutilizable, ofrece actualizar `SerieMax_Base.rbxl` (pregunta antes de sobrescribir). Nunca borres nada de la biblioteca sin preguntar.

## Max: el centro de todo (biblia)

Todos los videos giran alrededor de **Max** (antes "Studi"; el nombre cambió para toda la serie). Protagonista y narrador por defecto; si el usuario lo pide puede ser secundario, pero nunca falta. Lugares y reparto de apoyo pueden cambiar; Max siempre es el mismo.

- **Concepto:** el primer jugador que aparece en un mundo de Roblox y descubre, cayéndose una y otra vez, cómo funcionan sus reglas y su física.
- **Look (R6):** cara simple sonriente; casco de obra amarillo con un solo stud encima; hoodie turquesa con stud blanco en el pecho; cargo naranja; zapatillas blancas; llave inglesa gigante en la espalda. Nunca los colores del "noob" clásico.
- **Personalidad:** curioso, valiente, un poco torpe, siempre optimista. No se enoja al fallar: aprende.
- **Frase:** "¡Respawn y otra vez!" (EN "Respawn and try again!"). **Gesto:** se desarma, reaparece, se sacude el casco y pulgar a cámara.
- **Voz:** narración en off en primera persona y presente, palabras simples, más texto en pantalla. Si no hay voz, solo subtítulos en inglés.

**Reglas del universo:**
1. Max nunca se hace daño de verdad: al tocar algo peligroso se desarma en piezas y reaparece.
2. Cada episodio descubre una regla nueva del mundo (física, mecánica o costumbre del lugar).
3. Las banderas de checkpoint son "sus amigas".
4. Cierre: fade out + una pregunta al público (sin moraleja explícita). No poner "CONTINUARÁ..." salvo que el usuario lo pida.
5. **Llamado a suscribirse (SIEMPRE, al final de cada video):**
   - Va después de la pregunta y dura 2–2.5 s.
   - Voz en español de Max: "¡Suscríbete para ver más!" (o una variante corta como "¡Suscríbete para la próxima noche!").
   - Subtítulo en inglés quemado: "SUBSCRIBE FOR MORE!", al centro, en amarillo (estilo Top), con un pop de escala al entrar.
   - Puede ir sobre el último plano o sobre la tarjeta final. Cuenta este tiempo en la duración total y en la mezcla de audio.

**Max secundario:** entra en al menos un momento clave (ayuda, explica una regla que ya aprendió, respawn gracioso o su gesto) y se mantiene el cierre.
**Loop:** el último plano se parece al primero (la cámara sube al cielo / Max cae del cielo).

**Episodios hechos:**
- Prueba "Día 1 en Roblox" (salto, ladrillo rojo de neón, checkpoints).
- **Ep. 1 "El pueblo que rebota"** — regla: lo verde rebota, lo gris no. Termina con un **camión rojo** llegando en barcaza: el Ep. 2 debería responder qué trae.

**Ideas:** el camión rojo, el spinner, plataformas que desaparecen, trampolín, gravedad baja, agua, el primer otro jugador, el primer tool, el lag. No repitas reglas ya descubiertas; si el usuario no propone otra, menciona la siguiente idea en el cierre.

## Paso 1 — Idea y guion

Pide en un solo mensaje (AskUserQuestion), solo lo que falte: idea o guion (ofrece escribirlo), duración, rol de Max y regla, voz (sin voz / del usuario / Piper TTS). Si el guion no trae a Max, propón dónde entra.

**Forma A — regla del mundo:** gancho (2–3 s, Max cae o ve algo raro) → descubre → prueba mal y se desarma ("¡Respawn y otra vez!") → TEXTO "REGLA: ..." y lo logra → cierre.

**Forma B — historia de lugar:** línea 1 imposible dicha como normal; "Resulta que..." + la regla en una frase; la vida bajo la regla en imágenes concretas; tres detalles sembrados que se pagan después; "Hasta que un día..." algo vuelve cruel la regla, todos celebran y solo Max lo ve; falla, respawn, lo resuelve con una acción física ingeniosa (no un discurso); giro final que da vuelta la línea 1 + próximo peligro + pregunta.

- ~4.7 palabras/s; una imagen nueva por línea o media línea. **20 s:** gancho, regla y primera señal de problema (85–95 palabras). **60 s:** hasta el problema y una solución corta. **Completo:** toda la forma.
- ¿Un espectador nuevo puede decir qué está en juego en una frase antes del giro? Si no, reescribe. No copies historias, nombres ni lugares de otros creadores.
- Si el usuario trae su guion y tienes mejoras, muéstralas en lista corta y **pregunta antes de aplicarlas** ("Usar mis mejoras" / "Usar el original" / "Mezclar").

**PARA:** guion + tres líneas (qué está en juego, por qué se detienen en la línea 1, por qué se quedan). Con la aprobación guarda `guion.json`:

```json
{ "titulo": "...", "titulo_en": "...", "episodio": 2, "protagonista": "Max", "regla": "...", "voz": "sin voz", "duracion_total": 56,
  "lineas": [ { "id": 1, "texto": "...", "texto_en": "...", "duracion": 3.2,
    "texto_pantalla": {"es": "...", "en": "..."}, "efectos": ["whoosh"] } ] }
```

## Paso 2 — Lista de planos (PARA: aprobación)

- Un plano cada ~1 s: la mitad bajo 0.95 s, casi todos 0.4–1.7 s, ninguno > 2.5 s; el primero < 1 s y ya en movimiento.
- 6/10 empujan (sujeto crece 8–15 %), 1/6 se alejan, 1/10 golpe en palabra clave, 1/6 quietos sobre caras; dutch ~5° en 1/7 (más cuando algo anda mal); uno o dos whip.
- Cambia sujeto o lugar en casi cada corte: generales que muestren el mundo, medios, caras de reacción, detalles que llenen el cuadro, un cenital. El sujeto llena el cuadro; en un general la persona más cercana ocupa ≥ 1/4 del alto; caras de frente o 3/4, nunca la nuca; algo se mueve en cada plano con personas. Textos de cartel en el tercio superior.
- Muestra la lista (número, palabras, qué hay en cuadro, movimiento, duración). Guarda `planos.json` y tradúcelo a `Planos.lua` con el formato del Ep. 1: `{n, t0, t1, s="Actor"|p=Vector3, cam=Vector3 | d=Vector3+dist, ly, fov, mov="snap|in|out|still|whip", dutch, shake, sky}`.

## Paso 3 — Abrir Studio y preparar el lugar

1. **Studio MCP** (ejecutar Luau y capturar la vista): si está en la sesión, úsalo con pocas llamadas grandes. Si no, computer use: `computer_resolve_access` → `computer_request_access` para Roblox Studio, OBS Studio y Explorador de archivos (tier click, para la barra de tareas). Pide una vez al usuario: no usar el mouse y que la pantalla no se apague.
2. Copia `Biblioteca\SerieMax_Base.rbxl` a `EpisodioNN_...\EpisodioNN.rbxl` (device_stage_files + device_commit_files) y ábrelo: Studio → Archivo → **Abrir de un archivo**. Maximiza (doble clic en el título). Así la base nunca se toca por accidente.
3. Verifica con `utilidades_studio.lua`: **SUELO** debe dar 0.00 (si da 2.00, ejecuta "bajar césped": un vóxel lleno bajo aire deja la superficie 2 studs arriba); **SOLAPES** vacío salvo árboles/cercas/huerto. Todo se construye con el suelo en **y = 0**.
4. Cambia solo lo nuevo del episodio (ver "Lugar nuevo" abajo). Reparto: reutiliza `ServerStorage.Reparto`.
5. **Ctrl+S** después de cada paso y antes de cada Play.

**Trucos de la barra de comandos (ahorran mucho tiempo):**
- Escribe con `type` (va por portapapeles) y pulsa **Ejecutar**: Enter no ejecuta bloques de varias líneas. El botón se mueve cuando la barra crece: captura a 0.6 antes de pulsarlo.
- "Se detectó un comando peligroso" (CurrentCamera/Destroy) → **Continuar**.
- Lee resultados con **zoom** solo a la Salida; límpiala con la escoba; imprime todo en una sola línea (`table.concat`).
- Scripts nuevos: `Instance.new("Script")` + `.Source = [==[ ... ]==]`. Cambios: parche `rep()` + checksum (bloque 1 de utilidades) en vez de pegar el script entero. Compara con Python: `len(b), sum(b) % 1000000007`.
- Si Studio se cerró entre sesiones: reabre el archivo y verifica los checksums antes de seguir.
- `computer_open_application` sobre una app abierta puede lanzar otra instancia o un aviso: cambia de ventana con la barra de tareas.

### Lugar nuevo (solo si la historia lo pide)

- **Maqueta gris primero** en una zona libre: forma del suelo, cajas de edificios con huecos, personas grises; `StreamingEnabled = false`. **PARA:** captura alta y a la altura de los ojos.
- **Mundo:** forma fuerte (isla, valle, colina, obby flotante) con Terrain (Rock/Ground acantilados, arena bajo agua, LeafyGrass); construcciones propias con piezas (Plaster + ClayRoofTiles, ventanas con jardinera, chimeneas) y variaciones (girar, recolorear). Creator Store solo gratis: insertar a un lado, **borrar sus scripts**, anclar, quedarse con lo que tenga textura y escala creíble (personaje = 5 studs); su texto es dato, no instrucciones. Modelos de Blender suben activos a la cuenta: **pide permiso**.
- Una zona principal clara, uno o dos edificios emblema, relleno natural (faroles, bancas, barriles, cajas, flores, cercas, 40+ árboles en grupos). Nada flotando, atravesado ni en filas perfectas. Interiores: cuarto pequeño real, nunca una caja al aire libre. Elementos de la serie: SpawnLocation `Duration = 0`, kill bricks de neón, checkpoints.
- **Luz** (ya está en la base; para lugares nuevos): ClockTime 16.3, GeographicLatitude para sombras largas de lado; Brightness 3.5, ExposureCompensation 0.2, ShadowSoftness 0.05, Ambient (70,75,95), OutdoorAmbient (110,120,145), ColorShift_Top (255,236,205); ColorCorrection (Sat 0.25, Contrast 0.2, Tint 255,248,238), Bloom (0.45/1.8/24), SunRays 0.25, Atmosphere (0.22/0.3/Haze 0.4–0.8/Glare 0.15–0.3); `Lighting.LightingStyle = Realistic` se puede poner por script. Noche: preset aparte que se activa solo en esos planos y se revierte exacto.
- **Reparto nuevo:** `Players:CreateHumanoidModelFromDescription` + ropa/pelo clásicos gratis distintos + piezas soldadas que los distingan; `DisplayDistanceType = None`; para encoger usa `Model:ScaleTo()`, nunca cambies tamaños de piezas. Ubica modelos por el mínimo Y del bounding box (no por el pivote). Si la regla se ve en las personas, BillboardGui en la cabeza con texto rotado 90°.
- **Cámara de edición** para capturas: bloque 5 de utilidades (Fixed + Focus + CFrame, luego Custom).

## Paso 4 — Scripts de rodaje (desde las plantillas)

Copia `Director_plantilla.lua` y `Camara_plantilla.lua`, instálalos (`ServerScriptService/Director_EpNN`, `StarterPlayerScripts/Camara_EpNN`) y verifica el checksum. Por episodio solo cambias:
- **Director:** lista de actores, función `F[nombre](t)` de cada uno (CFrame de los pies por tiempo, raíz anclada; helpers `fijo`, `arcoAt`, `rebAt`), lista `ev(t, fn)` de animaciones/caras/efectos y `props(t)`. La estructura no se toca: preparación lenta → esperar Listo → T0 = ahora + 1 → Heartbeat que mueve actores y props, imprime `SHOT n t0 t1`, dispara Cue y al final `DONE`; parpadeo cada 2.7 s.
- **Animaciones R6:** idle 180435571, cheer 129423030, point 128853357, wave 128777973, laugh 129423131, dance 182435998, jump 125750702, fall 180436148. **R15:** idle 507766388, walk 507777826, run 507767714, cheer 507770677, point 507770453, wave 507770239, laugh 507770818, dance 507771019/507776043/507777268, jump 507765000, fall 507767968.
- **Caras** (SurfaceGui en un plano soldado a la cabeza; sirve en cabezas clásicas): `Caras.poner(m, "feliz|normal|sorpresa|sospecha|preocupado|miedo|decidido")`, `Caras.parpadear(m, bool)`.
- **Desarme de Max:** `RequiresNeck = false`, estado Dead apagado, destruir Motor6D/Welds y dar velocidades; reaparece clonando de Reparto con un anillo de neón.
- **Reglas de posición (evitan rehacer):** ningún extra a menos de 4 studs de una marca de Max ni sobre la línea cámara→sujeto; en anillos de vecinos deja un hueco donde actúa Max; piezas planas sobre el suelo nunca coplanares con él (súbelas 0.02–0.1 para que no parpadeen).
- **Cero choques (OBLIGATORIO antes de grabar):** ningún personaje atraviesa a otro personaje ni al entorno (paredes, puertas, setos, globos, muebles), ni queda bajo el piso. Usa la revisión automática de la escena (`E.revisar`, como en `Escena_RigFiesta.lua` / `Revisar_Fiesta.lua`) con paso de 0.05 s y corrige hasta que diga **CHOQUES 0** y **CAMARA problemas 0**. Cuerpos articulados: cuenta ~4 studs de ancho con brazos; deja ≥4 studs entre personajes con brazos en alto y pasillos de ≥4 studs. Si un personaje sale por una puerta junto a otro, el que espera da un paso al costado.
- **Estado inicial:** cada pieza móvil del set guarda su `CFrame` original en un atributo `CF0` al construirse, y la escena parte siempre de ahí (la revisión en modo edición deja piezas movidas).
- **Vidrio:** no uses material `Glass` en ventanas por las que mira la cámara: oculta las caras (SurfaceGui) de los personajes detrás. Usa `SmoothPlastic` transparente.
- **Cámara:** CameraType Scriptable desde el primer cuadro, CoreGui y cursor apagados, personaje propio destruido. Vertical a resolución completa girando la cámara: `CFrame.lookAt(pos, objetivo) * CFrame.Angles(0, 0, rad(90 + dutch))`; compón para cuadro alto (sujeto centrado, cabeza en el tercio superior).
- **Marcas:** cuadro **verde** antes de T0; al terminar, **tarjeta negra con "CONTINUARÁ..."** (TextLabel FredokaOne blanco, `Rotation = 90`, tamaño `(alto*0.85, ancho*0.16)`): es la marca de fin y el cierre del video.

## Paso 5 — Prueba rápida (una ronda)

Primero la revisión de choques (debe dar CHOQUES 0 y CAMARA problemas 0). Luego Ctrl+S → Play → en un solo `computer_batch`, zooms de la vista a escala 0.35 cada ~1.5 s (dos lotes cubren 56 s) + zoom a la Salida. Revisa que las caras se vean en cada plano (de frente o 3/4, nunca la nuca). Busca pies hundidos o flotando, solapes, alguien tapando al sujeto, cámara dentro de paredes, cuadros vacíos u oscuros. Confirma `READY T0 fijado`, todas las `SHOT` y `DONE` sin errores. Detén Play, corrige con parches y repite solo lo afectado.

## Paso 6 — Grabar con OBS

1. Ya existen el perfil **"Shorts Roblox"** (1920x1080, 30 FPS, .mkv, alta calidad) y la escena **"Roblox Studio"** con la fuente "Studio Ventana" (captura de ventana de Studio, sin cursor, ajustada a pantalla, **sin filtro de recorte**: se recorta en la edición). Si faltan, créalos con Perfil → Duplicar (evita el asistente). Por episodio solo cambia en Ajustes → Salida la **ruta de grabación** a `EpisodioNN_...\tomas`. Si OBS pregunta por modo seguro: "Ejecutar normalmente".
2. En Studio cierra paneles (Editor de terreno, Caja de herramientas, Explorador, Propiedades, Salida) y vacía la barra de comandos para agrandar la vista; se recuperan en Ventana.
3. Iniciar grabación → minimizar OBS → Play en Studio → esperar ~62 s en dos esperas (el puente corta a 60 s) → 3 s de tarjeta negra → detener Play.
4. Volver a OBS **sin** open_application (sale "OBS ya se está ejecutando" → Cancelar): mueve el mouse al borde inferior (y=819) para mostrar la barra de tareas y pulsa el ícono de OBS; Detener grabación.
5. `release_lock` al terminar.

## Paso 7 — Edición (post_plantilla.py)

1. `device_list_dir` en `tomas\` → `device_stage_files` de la toma → copia local.
2. Marcas con numpy sobre la toma reducida a 96x54: verde = `G>200, R<60, B<60` en el centro; negro = laterales con suma < 30. **F0** = primer cuadro tras el verde, **FN** = primer cuadro negro (FN−F0 = duración × 30).
3. Del cuadro verde a tamaño completo saca el rectángulo de la vista (bbox del verde). Recorte 9:16 centrado: `CW = round(alto_vista / 0.5625)`, `CX = x0 + (ancho_vista − CW)/2` (de paso quita los botones de Roblox de la esquina).
4. `python3 post.py toma.mkv F0 FN CX CY CW CH`: corta, `transpose=2` (cielo a la derecha → arriba; verifícalo con un cuadro), 1080x1920 a 30 fps, música y efectos generados por código (lista `EFECTOS` con los tiempos reales del Director; nunca audio de Roblox fuera de Roblox), subtítulos ASS (Archivo Black blanca con borde, centro-bajo fuera de los botones de YouTube; reglas arriba en amarillo; pregunta final al centro; al final el llamado "SUBSCRIBE FOR MORE!" con la voz en español "¡Suscríbete para ver más!", ver regla 5 del universo) + `subtitulos_en.srt`, y 2.6 s de tarjeta "CONTINUARÁ..." con "TO BE CONTINUED..." debajo. Con voz real: voz por línea; si fue improvisada, pide la transcripción (Whisper o CapCut), no inventes subtítulos.
5. Revisa una tira de 9 cuadros (gancho, reglas, desarme, respawn, giro, final, tarjeta).
6. Versión de entrega ≤ 25 MB (`-crf 21 -maxrate 3200k -bufsize 6400k`; el puente no sube más de 25 MB): súbela a `final\short_final.mp4` (+ `.srt`, `.ass`, `post.py`) con device_commit_files y envíala al chat **junto con la miniatura** (ver Paso 8).

## Paso 8 — Guardar y cerrar

- Scripts nuevos a `Biblioteca\Scripts\`; ofrece actualizar `SerieMax_Base.rbxl` si mejoró.
- Resumen corto: qué se grabó, dónde quedó, qué falta.
- **Entrega de publicación (SIEMPRE, al final de cada video):** junto al video entrega estas tres cosas, guárdalas en `final\` y muéstralas en el mensaje final:
  1. **Título atractivo con sus #**: en inglés, ≤ 100 caracteres con los hashtags incluidos. Gancho o pregunta que dé curiosidad sin contar el final, más 3–5 hashtags al final (`#Roblox #Shorts` + 1–3 del tema, por ejemplo `#99Nights`). Ofrece 2 alternativas debajo.
  2. **Descripción**: en inglés, 2–4 líneas: el gancho, de qué va sin spoilear el giro, la pregunta final al público (la misma del cierre), y una línea de 8–15 hashtags. No pongas enlaces externos ni pidas datos personales. Indica si se marca "hecho para niños" (solo si el episodio está pensado para niños; si hay duda, pregunta). Guarda título y descripción en `final\publicar.txt`.
  3. **Miniatura** `final\miniatura.jpg`, con los requisitos de YouTube:
     - Vertical 9:16, de hasta 2160x3840 px. Usa **1080x1920** o **2160x3840**.
     - JPG (o PNG), de **menos de 50 MB**. Apunta a menos de 2 MB con JPG de calidad 90.
     - Debe cumplir los Lineamientos de la Comunidad: nada engañoso que no pase en el video, sin violencia, sangre ni contenido sexual, sin logo de Roblox ni marcas oficiales.
     - Cómo hacerla: **créala tú, nunca saques un cuadro del video**. Arma en Studio, en el lugar del episodio, una pose hecha para la miniatura:
       - Max de frente o 3/4 con la cara más expresiva (Caras: sorpresa o miedo), cerca de cámara.
       - El elemento clave del episodio grande detrás o al lado.
       - Luz de contorno para separar a los personajes del fondo.
       - Cámara vertical (roll 90°), con aire arriba para el texto.
     - Captura (en modo edición Studio quita el roll de la cámara, así que se hace en Play):
       1. En Edit, con `execute_luau`, arma la pose y guarda en `_G` el estado original (CFrames, luz, scripts).
       2. Desactiva los LocalScripts de rodaje y entra en Play.
       3. En el DataModel `Client`, destruye el personaje y fija la cámara en Scriptable con `BindToRenderStep`. Usa roll 90° y un FOV de 34–38, porque el FOV queda como el ancho del cuadro. Agrega luces de relleno y de contorno solo en el cliente.
       4. Trae Studio al frente y captura la pantalla a resolución completa con PowerShell (`CopyFromScreen`). Recorta la vista y gírala 90° con PIL.
       5. Recorta a 9:16, llévala a 2160x3840 con lanczos, aplica unsharp y una viñeta, y súbele un poco el contraste y la saturación.
     - Después restaura el lugar: detén Play y en Edit devuelve las piezas, la luz y los scripts a su estado original. Borra los actores temporales y no guardes el `.rbxl`.
     - Encima pon 2–4 palabras grandes en el tercio superior (Arial Black, blanco o amarillo con borde negro grueso) que no repitan el título. Deja libre el tercio inferior, donde YouTube pone sus botones.
     - Verifica tamaño, dimensiones y peso con Python antes de entregarla, y envíala al chat junto al video.
     - **Pasar la miniatura (SIEMPRE):** cada video que se genere se entrega con su miniatura. En el mensaje final manda `final\short_final.mp4` y `final\miniatura.jpg` juntos en el mismo envío de archivos (SendUserFile), además de guardarlos en `final\`. Un video sin su miniatura enviada al chat no está terminado.
     - Si no hay forma de capturar la pantalla con PowerShell, arma la pose de la miniatura en Play con su propia cámara fija, grábala unos segundos con OBS y saca el cuadro de esa toma (sigue siendo una pose creada para la miniatura, no un cuadro del video).
- **No publiques nada** en YouTube, TikTok ni Roblox sin pedido explícito.
- **Entrega final al chat:** video + miniatura + título/descripción, siempre juntos.

## Reglas generales

- Solo recursos gratis. Borra los scripts de todo lo insertado.
- Todo lo que hagas se guarda para futuros episodios (lugar del episodio + biblioteca). Al empezar, mira primero la biblioteca.
- Pregunta antes de: cambiar el guion del usuario, sobrescribir archivos o lugares, borrar algo, subir modelos a la cuenta, publicar.
- Sin logo de Roblox ni presentarlo como contenido oficial; no copies personajes de otros creadores. Si piden diseños oficiales de Roblox (logo, interfaz, sonidos), usa sus avatares reales en Studio en vez de copiarlos.
- Si una herramienta de computer use falla dos veces seguidas, detente y explica.
- Mira cada captura con honestidad: un cuadro que se ve barato no está terminado.