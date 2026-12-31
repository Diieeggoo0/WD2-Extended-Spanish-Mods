<#
.SYNOPSIS
    Publica el anuncio de la version actual de DedSec Trainer Pro en Discord (WD2 - EXTENDED - ESP).
.EXAMPLE
    .\scripts\notify_discord.ps1 -WebhookUrl "https://discord.com/api/webhooks/YOUR_ID/YOUR_TOKEN"
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$WebhookUrl = $env:DISCORD_WEBHOOK_WD2E,
    [string]$Version = ""
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($WebhookUrl)) {
    Write-Host "[ERROR] Pasa -WebhookUrl o define la variable de entorno DISCORD_WEBHOOK_WD2E." -ForegroundColor Red
    exit 1
}

$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -LiteralPath (Join-Path $root "trainer\manifest.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$ver = if ($Version) { $Version.TrimStart("v") } else { $manifest.version }
$tag = "v$ver"
$repo = "Diieeggoo0/WD2-Extended-Spanish-Mods"
$asset = "WD2_Extended_Spanish_DedSec_Trainer_$tag.zip"

$changelog = Get-Content -LiteralPath (Join-Path $root "CHANGELOG.md") -Raw -Encoding UTF8
$pattern = "(?s)## \[$([regex]::Escape($ver))\][^\r\n]*\r?\n(.*?)(?=\r?\n## \[|\z)"
$m = [regex]::Match($changelog, $pattern)
$notes = if ($m.Success) { $m.Groups[1].Value.Trim() } else { "Nueva actualizacion disponible en GitHub Releases." }
if ($notes.Length -gt 1600) { $notes = $notes.Substring(0, 1597) + "..." }

$payload = @{
    username = "Syntex Labs Releases"
    embeds = @(
        @{
            title = "DedSec Trainer Pro $tag — Nueva Actualizacion"
            url = "https://github.com/$repo/releases/tag/$tag"
            description = $notes
            color = 55694
            fields = @(
                @{ name = "Version"; value = "``$tag``"; inline = $true }
                @{ name = "Modo"; value = "Offline (``-eac_launcher``) | Menu ``[F4]``"; inline = $true }
                @{ name = "Descarga Directa (ZIP)"; value = "[Descargar $asset](https://github.com/$repo/releases/download/$tag/$asset)"; inline = $false }
                @{ name = "Como Actualizar"; value = "Abre **Watch Dogs 2 Launcher Pro** -> Opcion ``[6]`` o ejecuta ``Install_DedSec_Trainer.bat``."; inline = $false }
            )
            footer = @{ text = "Syntex Labs | WD2 - EXTENDED - ESP (Channel 1588180602308395192)" }
        }
    )
} | ConvertTo-Json -Depth 6

Invoke-RestMethod -Uri $WebhookUrl.Trim() -Method Post -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($payload)) | Out-Null
Write-Host "[OK] Anuncio de DedSec Trainer Pro $tag enviado al canal WD2 - EXTENDED - ESP (1588180602308395192)." -ForegroundColor Green
