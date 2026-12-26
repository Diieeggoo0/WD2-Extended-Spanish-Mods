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

# 4. Verificar consistencia de version semantica en los 6 archivos de Release Policy
if ($mf -and $mf.version) {
    $verFull = $mf.version
    $verParts = $verFull.Split('.')
    $verShort = if ($verParts.Count -ge 2) { "$($verParts[0]).$($verParts[1])" } else { $verFull }

    $versionChecks = @(
        @{ Path = "trainer\main.lua";                 Pattern = [regex]::Escape("v$verFull") },
        @{ Path = "trainer\player\StateWatcher.lua";  Pattern = [regex]::Escape("v$verFull") },
        @{ Path = "trainer\ui\Theme.lua";             Pattern = [regex]::Escape("v$verShort") },
        @{ Path = "Install_DedSec_Trainer.bat";       Pattern = [regex]::Escape("v$verShort") },
        @{ Path = "README.md";                        Pattern = [regex]::Escape("v$verShort") },
        @{ Path = "CHANGELOG.md";                     Pattern = [regex]::Escape("## [$verFull]") }
    )

    $verMismatches = 0
    foreach ($vc in $versionChecks) {
        $fullPath = Join-Path $repoRoot $vc.Path
        if (-not (Test-Path -LiteralPath $fullPath)) {
            Write-Host "[ERROR] Falta archivo requerido: $($vc.Path)" -ForegroundColor Red
            $verMismatches++
            $errors++
        } else {
            $txt = [System.IO.File]::ReadAllText($fullPath)
            if ($txt -notmatch $vc.Pattern) {
                Write-Host "[ERROR] Version desincronizada en $($vc.Path) (esperado: $verFull / v$verShort)" -ForegroundColor Red
                $verMismatches++
                $errors++
            }
        }
    }
    if ($verMismatches -eq 0) {
        Write-Host "[OK] Version $verFull consistente en los 6 archivos de Release Policy + Theme.lua." -ForegroundColor Green
    }
}

# 5. Verificar que todos los include("...") en main.lua y menu/menu.lua existen en disco
$includeRoots = @(
    @{ File = (Join-Path $repoRoot "trainer\main.lua");      BaseDir = (Join-Path $repoRoot "trainer") },
    @{ File = (Join-Path $repoRoot "trainer\menu\menu.lua"); BaseDir = (Join-Path $repoRoot "trainer\menu") }
)
$missingIncludes = 0
foreach ($ir in $includeRoots) {
    if (Test-Path -LiteralPath $ir.File) {
        $txt = [System.IO.File]::ReadAllText($ir.File)
        $incMatches = [regex]::Matches($txt, 'include\s*\(\s*"([^"]+)"\s*\)')
        foreach ($im in $incMatches) {
            $rel = $im.Groups[1].Value.Replace('/', '\')
            $target = Join-Path $ir.BaseDir $rel
            if (-not (Test-Path -LiteralPath $target)) {
                Write-Host "[ERROR] include() faltante en $($ir.File): $rel" -ForegroundColor Red
                $missingIncludes++
                $errors++
            }
        }
    }
}
if ($missingIncludes -eq 0) {
    Write-Host "[OK] Todos los include() de main.lua y menu/menu.lua existen en disco." -ForegroundColor Green
}

# 6. Verificar sintaxis Lua si luac esta disponible en PATH
$luacCmd = Get-Command luac -ErrorAction SilentlyContinue
if ($luacCmd) {
    $syntaxErrs = 0
    foreach ($file in $luaFiles) {
        & $luacCmd.Source -p $file.FullName 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[ERROR] Error de sintaxis Lua en $($file.FullName)" -ForegroundColor Red
            $syntaxErrs++
            $errors++
        }
    }
    if ($syntaxErrs -eq 0) {
        Write-Host "[OK] Sintaxis Lua verificada con luac en $($luaFiles.Count) archivos." -ForegroundColor Green
    }
} else {
    Write-Host "[INFO] luac no instalado en PATH (validacion de sintaxis omitida)." -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "Resultado: $errors errores, $warnings avisos." -ForegroundColor Cyan
if ($errors -gt 0) {
    exit 1
}
exit 0
