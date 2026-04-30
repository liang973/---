$ErrorActionPreference = "Stop"

function Resolve-DefaultCodexConfig {
    if ([string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
        throw "USERPROFILE is not set, so the Codex config path cannot be resolved."
    }

    return (Join-Path $env:USERPROFILE ".codex\config.toml")
}

function Set-CodexBaseUrl {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath,

        [Parameter(Mandatory = $true)]
        [string]$BaseUrl,

        [string]$BackupSuffix = $null
    )

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        throw "Codex config not found: $ConfigPath"
    }

    if ([string]::IsNullOrWhiteSpace($BaseUrl)) {
        throw "BaseUrl cannot be empty."
    }

    if ([string]::IsNullOrWhiteSpace($BackupSuffix)) {
        $BackupSuffix = "backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    }

    $backupPath = "$ConfigPath.$BackupSuffix"
    Copy-Item -LiteralPath $ConfigPath -Destination $backupPath

    $text = Get-Content -LiteralPath $ConfigPath -Raw
    $line = "openai_base_url = `"$BaseUrl`""

    if ($text -match '(?m)^\s*openai_base_url\s*=') {
        $text = [regex]::Replace($text, '(?m)^\s*openai_base_url\s*=.*$', $line)
    }
    else {
        $text = $line + [Environment]::NewLine + $text
    }

    Set-Content -LiteralPath $ConfigPath -Value $text -Encoding UTF8

    [PSCustomObject]@{
        ConfigPath = $ConfigPath
        BackupPath = $backupPath
        BaseUrl = $BaseUrl
    }
}

function Test-CpaEndpoint {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BaseUrl,

        [int]$TimeoutSec = 3
    )

    try {
        Invoke-WebRequest -Uri $BaseUrl -UseBasicParsing -TimeoutSec $TimeoutSec | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Invoke-CodexCpaConnector {
    param(
        [string]$ConfigPath = (Resolve-DefaultCodexConfig),
        [string]$BaseUrl = "http://127.0.0.1:8317/v1",
        [switch]$SkipEndpointCheck
    )

    if (-not $SkipEndpointCheck) {
        $reachable = Test-CpaEndpoint -BaseUrl $BaseUrl
        if (-not $reachable) {
            Write-Warning "Could not reach $BaseUrl. The config can still be updated, but start CLIProxyAPI before using Codex."
        }
    }

    $result = Set-CodexBaseUrl -ConfigPath $ConfigPath -BaseUrl $BaseUrl

    Write-Host "Codex config updated."
    Write-Host "Config: $($result.ConfigPath)"
    Write-Host "Backup: $($result.BackupPath)"
    Write-Host "Base URL: $($result.BaseUrl)"

    return $result
}

if ($MyInvocation.InvocationName -ne ".") {
    Invoke-CodexCpaConnector @args | Out-Null
}
