# Blocky studio: first-time setup + character sheets for one project.
# Run from the studio folder:  powershell -ExecutionPolicy Bypass -File instalar_y_fichas.ps1 camion-rojo
param([string]$Project = "camion-rojo")
$ErrorActionPreference = "Continue"   # native tools print progress on stderr; failures are checked with $LASTEXITCODE
Set-Location $PSScriptRoot
$log = Join-Path $PSScriptRoot "instalar_log.txt"
Start-Transcript -Path $log -Force | Out-Null

function Need($cmd, $hint) {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) { Write-Host "FALTA $cmd : $hint" -ForegroundColor Red; Stop-Transcript | Out-Null; exit 1 }
}
Need node "instala Node.js 18 o mas nuevo desde https://nodejs.org"
Need npm "viene con Node.js"
# Python is optional for the sheets and the storyboard; it is needed later for the mix and the scores
$py = $null
foreach ($c in @("py", "python")) {
  if (Get-Command $c -ErrorAction SilentlyContinue) { try { $v = (& $c --version 2>&1) | Out-String } catch { $v = "" }; if ($v -match "Python 3\.(1[0-9])") { $py = $c; break } }
}
Write-Host "node $(node --version)  /  python: $(if ($py) { & $py --version } else { 'no instalado (se usa mas adelante)' })"

if (-not (Test-Path node_modules\remotion)) {
  Write-Host "== npm install (unos minutos)" -ForegroundColor Cyan
  npm install
  npm rebuild esbuild
}
if ($py -and -not (Test-Path .venv\Scripts\python.exe)) {
  Write-Host "== entorno de Python" -ForegroundColor Cyan
  & $py -m venv .venv
  .venv\Scripts\python -m pip install --upgrade pip
  .venv\Scripts\python -m pip install -r requirements.txt
}

New-Item -ItemType Directory -Force out | Out-Null
$p = "projects/$Project"
Write-Host "== fichas de personajes de $Project" -ForegroundColor Cyan
npx tsx scripts/sheet-props.ts $p sheet.cast
npx remotion still src/index.ts CastSheet "out/${Project}_cast.png" "--props=$p/sheet.json" --gl=angle
if ($LASTEXITCODE -ne 0) { Write-Host "ERROR al dibujar la ficha del reparto" -ForegroundColor Red }
npx tsx scripts/sheet-props.ts $p sheet.faces
npx remotion still src/index.ts FaceSheet "out/${Project}_faces.png" "--props=$p/sheet.json" --gl=angle
if ($LASTEXITCODE -ne 0) { Write-Host "ERROR al dibujar la ficha de caras" -ForegroundColor Red }
Write-Host "LISTO: out/${Project}_cast.png y out/${Project}_faces.png" -ForegroundColor Green
Stop-Transcript | Out-Null
