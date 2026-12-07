@echo off
cd /d "%~dp0"
set "PROY=%~1"
if "%PROY%"=="" set /p "PROY=Nombre del proyecto en projects\ (Enter = camion-rojo): "
if "%PROY%"=="" set "PROY=camion-rojo"
echo Instalando el estudio y generando las fichas de personajes: %PROY%
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar_y_fichas.ps1" %PROY%
echo.
echo Puedes cerrar esta ventana.
pause
