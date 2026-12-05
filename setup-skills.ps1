# Instala las skills del repo (video y lectura de sitios web) en la cuenta de Claude actual.
# Uso:  powershell -ExecutionPolicy Bypass -File .\setup-skills.ps1
# Copia .claude\skills\* a %USERPROFILE%\.claude\skills\ para que funcionen en cualquier carpeta.
# (Si abres este repo con Claude Code, las skills de .claude\skills ya se cargan solas.)

$ErrorActionPreference = 'Stop'
$origen  = Join-Path $PSScriptRoot '.claude\skills'
$destino = Join-Path $env:USERPROFILE '.claude\skills'
New-Item -ItemType Directory -Force $destino | Out-Null

Get-ChildItem $origen -Directory | ForEach-Object {
    $dst = Join-Path $destino $_.Name
    if (Test-Path $dst) {
        $bak = "$dst.bak_$(Get-Date -Format yyyyMMdd_HHmmss)"
        Move-Item $dst $bak
        Write-Host "Respaldo de la version anterior: $bak"
    }
    Copy-Item $_.FullName $dst -Recurse
    Write-Host "Instalada: $($_.Name)"
}

# agent-reach necesita su programa de linea de comandos (opcional).
if (-not (Get-Command agent-reach -ErrorAction SilentlyContinue)) {
    Write-Host ''
    Write-Host 'Aviso: el comando "agent-reach" no esta instalado. La skill agent-reach lo necesita.'
    Write-Host 'Ver: https://github.com/Panniantong/Agent-Reach'
}

Write-Host ''
Write-Host 'Listo. Reinicia Claude para que cargue las skills.'
