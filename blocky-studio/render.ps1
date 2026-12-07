# Final render of one project (run from the studio folder):  powershell -ExecutionPolicy Bypass -File render.ps1 camion-rojo
param([string]$Project = "camion-rojo")
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot
Start-Transcript -Path (Join-Path $PSScriptRoot "render_log.txt") -Force | Out-Null
$p = "projects/$Project"
npx tsx scripts/build-video.ts $p
npx remotion render src/index.ts Final "out/$Project.mp4" "--props=$p/final.json" --gl=angle --crf=16 --concurrency=2 --timeout=180000
if ($LASTEXITCODE -eq 0) { Write-Host "LISTO: out/$Project.mp4" -ForegroundColor Green } else { Write-Host "ERROR en el render" -ForegroundColor Red }
Stop-Transcript | Out-Null
