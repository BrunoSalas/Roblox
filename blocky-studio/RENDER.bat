@echo off
cd /d "%~dp0"
set "PROY=%~1"
if "%PROY%"=="" set /p "PROY=Nombre del proyecto en projects\ (Enter = camion-rojo): "
if "%PROY%"=="" set "PROY=camion-rojo"
echo Renderizando el video (unos 12 minutos): %PROY%
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0render.ps1" %PROY%
echo.
echo Puedes cerrar esta ventana.
pause
