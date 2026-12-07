# Max - Roblox Universe · blocky-studio

Shorts de la serie de Max animados **enteramente por código** (Three.js + Remotion): sin Roblox Studio, sin OBS.
Esta rama (`blocky-studio`) contiene solo el método actual.

| Carpeta / archivo | Qué es |
|---|---|
| `SETUP.bat` / `setup.ps1` | Configura todo en un PC nuevo y en otra cuenta de Claude |
| `CLAUDE.md` | Instrucciones que Claude lee al abrir el repo |
| `PASO-A-PASO.md` | Cómo se hizo el episodio "camion-rojo", etapa por etapa |
| `.claude/skills/blocky-3d-story-video/` | La skill (Claude Code la carga sola desde aquí) |
| `skill/blocky-3d-story-video.zip` | La misma skill para subir a claude.ai |
| `voz/es_MX-claude-high.onnx` | Voz de Max (Piper) |
| `blocky-studio/` | El estudio: motor, efectos de sonido, lecciones y proyectos |
| `.githooks/` | Hace que cada `git pull` vuelva a ejecutar el setup |

## Otra cuenta / otro PC
```
git clone -b blocky-studio https://github.com/BrunoSalas/Roblox.git
cd Roblox
SETUP.bat
```
Necesita Git, Node.js 18+ y Python 3.10+. El primer `SETUP.bat` activa los hooks; desde entonces **cada `git pull`
reconfigura solo** lo que haya cambiado (skill, paquetes de npm y de Python).
En claude.ai (web), sube además `skill/blocky-3d-story-video.zip` en Ajustes > Capacidades > Skills.
