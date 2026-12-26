# scripts/validate_release.ps1 - Validador automatico pre-release para DedSec Trainer Pro
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$errors = 0
$warnings = 0

Write-Host "=== VALIDACION PRE-RELEASE: DEDSEC TRAINER PRO ===" -ForegroundColor Cyan

# 1. Verificar cero binarios prohibidos en el repositorio
$forbidden = Get-ChildItem -Path $repoRoot -Recurse -File -Force |
    Where-Object {
        $_.FullName -notmatch '\\\.git\\' -and
        $_.Extension -match '^\.(dll|exe|dat|fat|loc|zip|rar|7z)$'
    }
if ($forbidden) {
    foreach ($f in $forbidden) {
        Write-Host "[ERROR] Binario prohibido detectado: $($f.FullName)" -ForegroundColor Red
        $errors++
    }
} else {
    Write-Host "[OK] 0 binarios prohibidos (.dll/.exe/.dat/.fat/.loc/.zip)." -ForegroundColor Green
}

# 2. Verificar manifest.json
$manifestPath = Join-Path $repoRoot "trainer\manifest.json"
if (-not (Test-Path -LiteralPath $manifestPath)) {
    Write-Host "[ERROR] Falta trainer\manifest.json" -ForegroundColor Red
    $errors++
} else {
    $mf = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    if ($mf.keyBinds.menu -ne "F4") {
        Write-Host "[ERROR] manifest.json debe tener keyBinds.menu = F4" -ForegroundColor Red
        $errors++
    } else {
        Write-Host "[OK] manifest.json valido (version $($mf.version), menu = F4)." -ForegroundColor Green
    }
}

# 3. Verificar ASCII puro y sin d3d.DrawText en trainer/*.lua
$luaFiles = Get-ChildItem -Path (Join-Path $repoRoot "trainer") -Recurse -Filter "*.lua"
$nonAsciiHits = 0
$d3dHits = 0
$longHints = 0

foreach ($file in $luaFiles) {
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    for ($i = 0; $i -lt $bytes.Length; $i++) {
        if ($bytes[$i] -gt 127) {
            Write-Host "[ERROR] Caracter no-ASCII en $($file.FullName) (byte offset $i)" -ForegroundColor Red
            $nonAsciiHits++
            $errors++
            break
        }
    }

    $content = [System.IO.File]::ReadAllText($file.FullName)
    if ($content -match 'd3d\.DrawText') {
        Write-Host "[ERROR] Uso prohibido de d3d.DrawText en $($file.FullName)" -ForegroundColor Red
        $d3dHits++
        $errors++
    }

    # Revisar hints de AddButton("titulo", "hint", ...)
    $matches = [regex]::Matches($content, 'AddButton\s*\(\s*"[^"]*"\s*,\s*"([^"]*)"')
    foreach ($m in $matches) {
        $hint = $m.Groups[1].Value
        if ($hint.Length -gt 42) {
            Write-Host "[AVISO] Hint > 42 chars ($($hint.Length)) en $($file.Name): '$hint'" -ForegroundColor Yellow
            $longHints++
            $warnings++
        }
    }
}

if ($nonAsciiHits -eq 0) {
    Write-Host "[OK] $($luaFiles.Count) archivos Lua verificados: 100% ASCII puro." -ForegroundColor Green
}
if ($d3dHits -eq 0) {
    Write-Host "[OK] 0 usos de d3d.DrawText (100% UI.SimpleMenu nativo)." -ForegroundColor Green
}
if ($longHints -eq 0) {
    Write-Host "[OK] Todos los hints literales de AddButton <= 42 caracteres." -ForegroundColor Green
}

Write-Host ""
Write-Host "Resultado: $errors errores, $warnings avisos." -ForegroundColor Cyan
if ($errors -gt 0) {
    exit 1
}
exit 0
