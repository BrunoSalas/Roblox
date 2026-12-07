@echo off
cd /d "%~dp0"
set "PROY=%~1"
if "%PROY%"=="" set /p "PROY=Nombre del proyecto en projects\ (Enter = camion-rojo): "
if "%PROY%"=="" set "PROY=camion-rojo"
echo Generando el storyboard: %PROY%
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tablero.ps1" %PROY%
echo.
echo Puedes cerrar esta ventana.
pause
