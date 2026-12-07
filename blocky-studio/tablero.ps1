# Storyboard for one project: build the video data, then render one frame per shot in batches of 17.
# Run from the studio folder:  powershell -ExecutionPolicy Bypass -File tablero.ps1 camion-rojo
param([string]$Project = "camion-rojo")
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot
Start-Transcript -Path (Join-Path $PSScriptRoot "tablero_log.txt") -Force | Out-Null
$p = "projects/$Project"
Write-Host "== build-video" -ForegroundColor Cyan
npx tsx scripts/build-video.ts $p
if ($LASTEXITCODE -ne 0) { Write-Host "ERROR en build-video" -ForegroundColor Red; Stop-Transcript | Out-Null; exit 1 }
npx tsx scripts/storyboard.ts $p
if ($LASTEXITCODE -ne 0) { Write-Host "ERROR en storyboard" -ForegroundColor Red; Stop-Transcript | Out-Null; exit 1 }
$n = (Get-Content "$p/storyboard.json" -Raw | ConvertFrom-Json).shots.shots.Count
$out = "out/${Project}_board"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force $out | Out-Null
for ($a = 0; $a -lt $n; $a += 17) {
  $b = [Math]::Min($a + 16, $n - 1)
  $tmp = "out/_batch"
  if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
  Write-Host "== cuadros $a a $b de $($n - 1)" -ForegroundColor Cyan
  npx remotion render src/index.ts Final $tmp "--props=$p/storyboard.json" --sequence --image-format=jpeg --gl=angle --concurrency=1 --timeout=180000 "--frames=$a-$b"
  if ($LASTEXITCODE -ne 0) { Write-Host "ERROR en los cuadros $a a $b" -ForegroundColor Red }
  Get-ChildItem $tmp -Filter *.jpeg | ForEach-Object {
    $num = [int]([regex]::Match($_.BaseName, '(\d+)$').Groups[1].Value)
    Move-Item $_.FullName (Join-Path $out ("{0:D3}.jpeg" -f $num)) -Force
  }
}
Write-Host "LISTO: $((Get-ChildItem $out).Count) cuadros en $out" -ForegroundColor Green
Stop-Transcript | Out-Null
