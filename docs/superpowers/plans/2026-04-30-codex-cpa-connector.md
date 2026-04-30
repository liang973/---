# Codex CPA Connector Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a small GitHub-ready evidence project that shows an AI-assisted workflow for connecting Codex Desktop to a local CLIProxyAPI endpoint.

**Architecture:** The project contains one PowerShell script with focused functions for locating files, backing up Codex config, updating `openai_base_url`, and optionally validating the local endpoint. Tests exercise the script functions through temporary files so behavior is repeatable without touching the user's real Codex config.

**Tech Stack:** PowerShell 5+, plain Markdown, Git.

---

### Task 1: Script Behavior Tests

**Files:**
- Create: `tests/run-tests.ps1`
- Create later: `scripts/connect-codex-cpa.ps1`

- [ ] **Step 1: Write the failing tests**

```powershell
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

    Write-Host "All tests passed."
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1`

Expected: FAIL because `scripts\connect-codex-cpa.ps1` does not exist yet.

### Task 2: Connector Script

**Files:**
- Create: `scripts/connect-codex-cpa.ps1`
- Test: `tests/run-tests.ps1`

- [ ] **Step 1: Implement the minimal script**

Create functions:
- `Set-CodexBaseUrl` backs up the config and replaces or inserts `openai_base_url`.
- `Test-CpaEndpoint` performs a lightweight local HTTP check.
- `Resolve-DefaultCodexConfig` returns `%USERPROFILE%\.codex\config.toml`.
- `Invoke-CodexCpaConnector` wires parameters to the functions for direct use.

- [ ] **Step 2: Run tests to verify pass**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1`

Expected: PASS with `All tests passed.`

### Task 3: Evidence Documentation

**Files:**
- Create: `README.md`
- Create: `docs\application-evidence.md`
- Create: `docs\application-answer.md`

- [ ] **Step 1: Write README**

README should explain the problem, solution, usage command, safety model, and relationship to CLIProxyAPI without claiming unverified production usage.

- [ ] **Step 2: Write application evidence**

Evidence doc should summarize AI Agent involvement, implementation scope, and verification command output.

- [ ] **Step 3: Write form answer**

Application answer should provide concise Chinese text for form section 04 and evidence guidance for section 05.

### Task 4: Git Publish

**Files:**
- All project files.

- [ ] **Step 1: Initialize Git and inspect status**

Run: `git init`, then `git status --short`.

- [ ] **Step 2: Commit intended files only**

Run: `git add README.md docs scripts tests`, then `git commit -m "Add Codex CPA connector evidence project"`.

- [ ] **Step 3: Add remote and push**

Run: `git remote add origin https://github.com/liang973/---.git`, then `git push -u origin main`.

Expected: Push succeeds if local GitHub credentials are available. If credentials are missing, leave the committed repository ready for manual push.
