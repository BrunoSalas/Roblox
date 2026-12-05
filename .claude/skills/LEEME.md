# Skills del proyecto

| Skill | Para qué |
|---|---|
| `crear-video-roblox` | Crear un short 9:16 de la serie de Max: guion, Roblox Studio, grabación con OBS, subtítulos y miniatura. Con la palabra "setting" solo configura Studio, OBS y las apps. |
| `agent-reach` | Leer sitios web y plataformas (YouTube, Reddit, X, GitHub, etc.) en modo solo lectura. Necesita el programa `agent-reach` (https://github.com/Panniantong/Agent-Reach). |

## Instalar en otra cuenta de Claude

1. Clonar el repo: `git clone https://github.com/BrunoSalas/Roblox.git`
2. **Opción A (solo en este proyecto):** abrir la carpeta del repo con Claude Code; las skills de `.claude/skills` se cargan solas.
3. **Opción B (en todas las carpetas):** desde la carpeta del repo, ejecutar:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup-skills.ps1
   ```

   y reiniciar Claude.

## Navegador

Las skills de navegador (navegador integrado de la app y "Claude in Chrome") vienen con la app de Claude, no se copian:

- **Navegador integrado:** viene activado en la app de escritorio.
- **Claude in Chrome:** instalar la extensión "Claude" desde la Chrome Web Store e iniciar sesión con la cuenta.
- **Computer use** (manejar OBS y Roblox Studio): activarlo en la app de escritorio (Ajustes → Computer use).
