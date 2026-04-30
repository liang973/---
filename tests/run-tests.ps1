$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $repoRoot "scripts\connect-codex-cpa.ps1"
. $scriptPath

function Assert-Equal {
    param(
        [object]$Actual,
        [object]$Expected,
        [string]$Message
    )

    if ($Actual -ne $Expected) {
        throw "$Message Expected '$Expected' but got '$Actual'."
    }
}

function Assert-MatchText {
    param(
        [string]$Actual,
        [string]$Pattern,
        [string]$Message
    )

    if ($Actual -notmatch $Pattern) {
        throw "$Message Pattern '$Pattern' was not found."
    }
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("codex-cpa-test-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null

try {
    $configPath = Join-Path $tempRoot "config.toml"
    Set-Content -LiteralPath $configPath -Encoding UTF8 -Value @"
model = "gpt-5"
openai_base_url = "https://example.invalid/v1"
approval_policy = "on-request"
"@

    $result = Set-CodexBaseUrl -ConfigPath $configPath -BaseUrl "http://127.0.0.1:8317/v1" -BackupSuffix "test-backup"
    $updated = Get-Content -LiteralPath $configPath -Raw

    Assert-MatchText $updated 'openai_base_url = "http://127\.0\.0\.1:8317/v1"' "Existing base URL should be replaced."
    Assert-MatchText $updated 'model = "gpt-5"' "Unrelated config should be preserved."
    Assert-Equal (Test-Path -LiteralPath $result.BackupPath) $true "Backup file should be created."

    $configWithoutBaseUrl = Join-Path $tempRoot "config-without-base-url.toml"
    Set-Content -LiteralPath $configWithoutBaseUrl -Encoding UTF8 -Value 'model = "gpt-5"'

    Set-CodexBaseUrl -ConfigPath $configWithoutBaseUrl -BaseUrl "http://127.0.0.1:8317/v1" -BackupSuffix "insert-test" | Out-Null
    $inserted = Get-Content -LiteralPath $configWithoutBaseUrl -Raw

    Assert-MatchText $inserted '^openai_base_url = "http://127\.0\.0\.1:8317/v1"' "Missing base URL should be inserted at the top."
    Assert-MatchText $inserted 'model = "gpt-5"' "Existing content should remain after insertion."

    $cliConfigPath = Join-Path $tempRoot "cli-config.toml"
    Set-Content -LiteralPath $cliConfigPath -Encoding UTF8 -Value 'model = "gpt-5"'

    powershell -ExecutionPolicy Bypass -File $scriptPath -ConfigPath $cliConfigPath -BaseUrl "http://127.0.0.1:8317/v1" -SkipEndpointCheck | Out-Null
    $cliUpdated = Get-Content -LiteralPath $cliConfigPath -Raw

    Assert-MatchText $cliUpdated '^openai_base_url = "http://127\.0\.0\.1:8317/v1"' "Command-line invocation should update the provided config path."

    Write-Host "All tests passed."
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
