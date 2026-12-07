@echo off
cd /d "%~dp0"
echo Configurando Max - Roblox Universe (blocky-studio)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
echo.
echo El registro quedo en setup_log.txt. Puedes cerrar esta ventana.
pause
