<#
.SYNOPSIS
    Publica un Embed premium Syntex Labs de la version actual de DedSec Trainer Pro en Discord.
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
$repoUrl = "https://github.com/$repo"
$releaseUrl = "$repoUrl/releases/tag/$tag"
$asset = "WD2_Extended_Spanish_DedSec_Trainer_$tag.zip"
$downloadUrl = "$repoUrl/releases/download/$tag/$asset"
$avatar = "https://avatars.githubusercontent.com/Diieeggoo0"
$banner = "https://opengraph.githubassets.com/$tag/$repo"

$changelog = Get-Content -LiteralPath (Join-Path $root "CHANGELOG.md") -Raw -Encoding UTF8
$pattern = "(?s)## \[$([regex]::Escape($ver))\][^\r\n]*\r?\n(.*?)(?=\r?\n## \[|\z)"
$m = [regex]::Match($changelog, $pattern)
$notes = if ($m.Success) { $m.Groups[1].Value.Trim() } else { "Nueva actualizacion disponible en GitHub Releases." }
$notes = [regex]::Replace($notes, '(?m)^###\s+([^\r\n]+)', '### ✨ $1')
$notes = [regex]::Replace($notes, '(?m)^  -\s+', '  ▸ ')
$notes = [regex]::Replace($notes, '(?m)^-\s+', '• ')
if ($notes.Length -gt 3200) { $notes = $notes.Substring(0, 3197) + "..." }

$payload = @{
    username = "SYNTEX LABS • Releases"
    avatar_url = $avatar
    embeds = @(
        @{
            author = @{
                name = "SYNTEX LABS · WATCH_DOGS 2 EXTENDED (ESP)"
                url = $repoUrl
                icon_url = $avatar
            }
            title = "🚀 DedSec Trainer Pro $tag — Nueva Versión Disponible"
            url = $releaseUrl
            description = "$notes`n`n▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬"
            color = 55694
            thumbnail = @{ url = $avatar }
            image = @{ url = $banner }
            fields = @(
                @{ name = "🏷️ Versión"; value = "``$tag``"; inline = $true }
                @{ name = "🎮 Modo / Tecla"; value = "Offline (``-eac_launcher``) · ``[F4]``"; inline = $true }
                @{ name = "🛡️ Estado"; value = "Verificado · 0 Binarios"; inline = $true }
                @{ name = "📦 Descarga Directa"; value = "⬇️ [**Descargar $asset**]($downloadUrl)"; inline = $false }
                @{ name = "🔗 Enlaces Oficiales"; value = "🏠 [Repositorio GitHub]($repoUrl)  •  📋 [Release $tag]($releaseUrl)  •  📖 [Guía Instalación]($repoUrl/blob/main/docs/INSTALL_GUIDE.md)"; inline = $false }
                @{ name = "⚡ Actualización en 1 Clic"; value = "Abre **Watch Dogs 2 Launcher Pro** → Opción ``[6]`` *(Auto-Updater)* o ejecuta ``Install_DedSec_Trainer.bat``. En juego: ``F1`` → ``reloadall``."; inline = $false }
            )
            footer = @{
                text = "Syntex Labs • DedSec Trainer Pro • Solo Modo Solitario (MIT)"
                icon_url = $avatar
            }
            timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        }
    )
} | ConvertTo-Json -Depth 6

Invoke-RestMethod -Uri $WebhookUrl.Trim() -Method Post -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($payload)) | Out-Null
Write-Host "[OK] Embed premium de DedSec Trainer Pro $tag enviado a WD2-EXTENDED-ESP." -ForegroundColor Green
