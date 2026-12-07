@echo off
cd /d "%~dp0"
set "PROY=%~1"
if "%PROY%"=="" set /p "PROY=Nombre del proyecto en projects\ (Enter = camion-rojo): "
if "%PROY%"=="" set "PROY=camion-rojo"
powershell -NoProfile -ExecutionPolicy Bypass -Command "npx remotion still src/index.ts Final out/%PROY%_thumb.png --props=projects/%PROY%/thumb.json --gl=angle 2>&1 | Tee-Object -FilePath thumb_log.txt"
pause
