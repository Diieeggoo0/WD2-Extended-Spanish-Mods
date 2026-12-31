<#
.SYNOPSIS
    Sincroniza automaticamente ambos repositorios de GitHub con los dos canales de Discord
    usando GitHub Webhooks nativos (/github) + GitHub Actions Secrets para Releases con ZIP.
.EXAMPLE
    .\scripts\setup_github_discord_sync.ps1 -Wd2eWebhook "https://discord.com/api/webhooks/..." -SfpdfrWebhook "https://discord.com/api/webhooks/..."
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$Wd2eWebhook = "",
    [Parameter(Mandatory = $false)]
    [string]$SfpdfrWebhook = "",
    [switch]$UseNativeGitHubWebhook
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Wd2eWebhook)) {
    $Wd2eWebhook = Read-Host "Pega la URL del Webhook de Discord para [WD2 - EXTENDED - ESP] (Canal 1588180602308395192)"
}
if ([string]::IsNullOrWhiteSpace($SfpdfrWebhook)) {
    $SfpdfrWebhook = Read-Host "Pega la URL del Webhook de Discord para [MOD POLICIA ESP/EN] (Canal 1588180804377509928)"
}

$Wd2eWebhook = $Wd2eWebhook.Trim().TrimEnd("/")
$SfpdfrWebhook = $SfpdfrWebhook.Trim().TrimEnd("/")

function Configure-Repo {
    param([string]$Repo, [string]$SecretName, [string]$WebhookUrl)
    if ([string]::IsNullOrWhiteSpace($WebhookUrl)) { return }

    Write-Host "`n=== Configurando $Repo ===" -ForegroundColor Cyan
    # 1. Guardar Secret para GitHub Actions (Embeds Syntex Labs en push y release con enlace ZIP)
    $WebhookUrl | gh secret set $SecretName --repo $Repo
    Write-Host "[OK] Secret $SecretName configurado en $Repo." -ForegroundColor Green

    # 2. Opcional: Webhook nativo de GitHub -> Discord (/github)
    if ($UseNativeGitHubWebhook) {
        $ghUrl = if ($WebhookUrl.EndsWith("/github")) { $WebhookUrl } else { "$WebhookUrl/github" }
        $body = @{
            name = "web"
            active = $true
            events = @("push", "release")
            config = @{
                url = $ghUrl
                content_type = "json"
                insecure_ssl = "0"
            }
        } | ConvertTo-Json -Depth 4
        $body | gh api "repos/$Repo/hooks" -X POST --input - | Out-Null
        Write-Host "[OK] Webhook nativo GitHub->Discord (/github) creado en $Repo." -ForegroundColor Green
    }
}

Configure-Repo -Repo "Diieeggoo0/WD2-Extended-Spanish-Mods" -SecretName "DISCORD_WEBHOOK_WD2E" -WebhookUrl $Wd2eWebhook
Configure-Repo -Repo "Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR" -SecretName "DISCORD_WEBHOOK_SFPDFR" -WebhookUrl $SfpdfrWebhook

Write-Host "`n[LISTO] Sincronizacion GitHub <-> Discord activada en ambos repositorios!" -ForegroundColor Green
