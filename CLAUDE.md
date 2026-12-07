# Instrucciones para Claude (cualquier cuenta)

Este repo es la serie de YouTube Shorts **"Max - Roblox Universe"**. Los videos se hacen **solo por código**
con el estudio `blocky-studio/` (Three.js + Remotion) y la skill `blocky-3d-story-video`.
**No** se usa Roblox Studio, OBS ni grabación de pantalla: ese método anterior ya no existe en esta rama.

## Al clonar o después de un `git pull`
1. Si falta `blocky-studio/node_modules`, `blocky-studio/.venv` o la skill en `%USERPROFILE%\.claude\skills\blocky-3d-story-video`,
   ejecuta `SETUP.bat` (o `powershell -ExecutionPolicy Bypass -File .\setup.ps1`). Después del primer setup,
   cada `git pull` lo vuelve a ejecutar solo (hook `.githooks/post-merge`).
2. Lee `setup_log.txt` y avisa al usuario de cualquier línea `AVISO` (falta Node.js, Python o la voz).
3. Si trabajas desde claude.ai (web) y la skill no está en la cuenta, pide al usuario subir
   `skill/blocky-3d-story-video.zip` en Ajustes > Capacidades > Skills.

## Para hacer un video
- Usa la skill `blocky-3d-story-video` (también la carpeta `.claude/skills/` de este repo, que Claude Code carga sola).
- Antes de empezar lee `blocky-studio/lab/lessons.md` y el último informe en `blocky-studio/lab/reports/`.
- Guía con el ejemplo real del episodio "camion-rojo": `PASO-A-PASO.md`.
- Voz de Max: `voz/es_MX-claude-high.onnx` (Piper) con `blocky-studio/tools/narrar.py`.
- Audio en español, subtítulos en inglés. Habla con el usuario en español.
