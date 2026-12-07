# Max - Roblox Universe / blocky-studio : configuracion automatica para cualquier PC y cualquier cuenta de Claude.
# Uso manual:   doble clic en SETUP.bat   (o: powershell -ExecutionPolicy Bypass -File .\setup.ps1)
# Uso automatico: despues del primer SETUP, cada "git pull" lo vuelve a ejecutar solo (hook .githooks/post-merge)
#                 con -Auto, que solo reinstala lo que cambio.
param([switch]$Auto)
$ErrorActionPreference = "Continue"
$root   = $PSScriptRoot
$studio = Join-Path $root "blocky-studio"
Set-Location $root
Start-Transcript -Path (Join-Path $root "setup_log.txt") -Force | Out-Null
function Ok($m)   { Write-Host "OK    $m" -ForegroundColor Green }
function Warn($m) { Write-Host "AVISO $m" -ForegroundColor Yellow }
function Step($m) { Write-Host "==    $m" -ForegroundColor Cyan }

# 1. Hooks de git: a partir de ahora cada pull vuelve a ejecutar este setup
# Git: el del PATH, o el que trae GitHub Desktop, o Git for Windows
function Find-Git {
  $g = Get-Command git -ErrorAction SilentlyContinue
  if ($g) { return $g.Source }
  $c = @()
  $c += Get-ChildItem "$env:LOCALAPPDATA\GitHubDesktop\app-*\resources\app\git\cmd\git.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object FullName
  $c += "$env:ProgramFiles\Git\cmd\git.exe", "${env:ProgramFiles(x86)}\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe"
  foreach ($p in $c) { if ($p -and (Test-Path $p)) { $env:PATH = (Split-Path $p) + ";" + $env:PATH; return $p } }
  return $null
}
if (Find-Git) {
  git -C $root config core.hooksPath .githooks
  Ok "hooks de git activados (cada pull ejecuta setup.ps1 -Auto)"
}

# 2. Skill blocky-3d-story-video en la cuenta local de Claude (%USERPROFILE%\.claude\skills)
Step "skill blocky-3d-story-video"
$src  = Join-Path $root ".claude\skills\blocky-3d-story-video"
$dest = Join-Path $env:USERPROFILE ".claude\skills"
New-Item -ItemType Directory -Force $dest | Out-Null
$dst = Join-Path $dest "blocky-3d-story-video"
$hashSrc = (Get-FileHash (Join-Path $src "SKILL.md")).Hash
$hashDst = if (Test-Path (Join-Path $dst "SKILL.md")) { (Get-FileHash (Join-Path $dst "SKILL.md")).Hash } else { "" }
if ($hashSrc -ne $hashDst -or -not $Auto) {
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  Copy-Item $src $dst -Recurse
  Ok "skill instalada en $dst"
} else { Ok "skill ya al dia" }

# El metodo anterior (Roblox Studio + OBS) ya no se usa: se desactiva si estaba instalado (se renombra, no se borra)
$vieja = Join-Path $dest "crear-video-roblox"
if (Test-Path $vieja) {
  Rename-Item $vieja ("crear-video-roblox.desactivada_" + (Get-Date -Format yyyyMMdd_HHmmss))
  Warn "skill vieja crear-video-roblox desactivada (renombrada en $dest)"
}

# 3. Programas que hacen falta
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) { Warn "FALTA Node.js 18+  ->  https://nodejs.org  (instalalo y vuelve a ejecutar SETUP.bat)" }
$py = $null
foreach ($c in @("py", "python")) {
  if (Get-Command $c -ErrorAction SilentlyContinue) {
    try { $v = (& $c --version 2>&1) | Out-String } catch { $v = "" }
    if ($v -match "Python 3\.(1[0-9])") { $py = $c; break }
  }
}
if (-not $py) { Warn "FALTA Python 3.10+  ->  https://www.python.org  (marca 'Add to PATH')" }

# 4. Dependencias del estudio, solo si cambiaron (sello con el hash de package-lock y requirements)
$stamp = Join-Path $studio ".setup_stamp"
$firma = ((Get-FileHash (Join-Path $studio "package-lock.json")).Hash + (Get-FileHash (Join-Path $studio "requirements.txt")).Hash)
$previa = if (Test-Path $stamp) { Get-Content $stamp -Raw } else { "" }
$faltan = -not (Test-Path (Join-Path $studio "node_modules\remotion")) -or -not (Test-Path (Join-Path $studio ".venv\Scripts\python.exe"))
if ($faltan -or $previa.Trim() -ne $firma) {
  Set-Location $studio
  if ($node) {
    Step "npm install (unos minutos)"
    npm install
    npm rebuild esbuild
  }
  if ($py) {
    if (-not (Test-Path ".venv\Scripts\python.exe")) { Step "entorno de Python"; & $py -m venv .venv }
    Step "paquetes de Python"
    .venv\Scripts\python -m pip install --upgrade pip
    .venv\Scripts\python -m pip install -r requirements.txt
  }
  New-Item -ItemType Directory -Force out, public\audio | Out-Null
  if ($node -and $py) { Set-Content $stamp $firma }
  Set-Location $root
} else { Ok "dependencias del estudio ya al dia" }

# 5. Voz de Max (Piper)
if (Test-Path (Join-Path $root "voz\es_MX-claude-high.onnx")) { Ok "voz de Max: voz\es_MX-claude-high.onnx" }
else { Warn "no esta voz\es_MX-claude-high.onnx (la voz de Max)" }

Write-Host ""
Write-Host "LISTO. Si es la primera vez en esta cuenta de Claude:" -ForegroundColor Green
Write-Host "  - Claude Code / app de escritorio: reinicia Claude para que cargue la skill."
Write-Host "  - claude.ai (web): sube skill\blocky-3d-story-video.zip en Ajustes > Capacidades > Skills."
Stop-Transcript | Out-Null
