# Codex CPA Connector

A small evidence project for connecting Codex Desktop to a local CLIProxyAPI endpoint.

The project focuses on one practical workflow: when Codex Desktop needs to use a local
CLIProxyAPI service, the script updates the Codex config safely by creating a backup and
setting `openai_base_url`.

## Why This Exists

AI coding tools often use different model accounts, local configs, and API surfaces.
CLIProxyAPI can provide a unified local endpoint for Codex, Claude Code, Gemini CLI, and
OpenAI-compatible clients, but desktop tools still need a correct local base URL.

This connector automates that small but error-prone step.

## What It Does

- Finds the default Codex config at `%USERPROFILE%\.codex\config.toml`.
- Creates a timestamped backup before modifying the file.
- Replaces an existing `openai_base_url` value or inserts one at the top.
- Optionally checks whether the local CLIProxyAPI endpoint is reachable.
- Keeps account tokens and OAuth files out of the repository.

## Usage

From this repository:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\connect-codex-cpa.ps1
```

Use a custom endpoint:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\connect-codex-cpa.ps1 -BaseUrl "http://127.0.0.1:8317/v1"
```

Skip the endpoint check when CLIProxyAPI is not running yet:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\connect-codex-cpa.ps1 -SkipEndpointCheck
```

## Verification

Run the local tests:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

Expected output:

```text
All tests passed.
```

The tests use temporary config files and do not modify the real Codex config.

## AI Agent Workflow

This project was created as a compact artifact for an AI-agent application form. Codex was
used to inspect the local CLIProxyAPI direction, turn the manual config repair step into a
repeatable script, write test coverage for the config update behavior, and generate the
application evidence documents.

Human review is still required before running the script on a real machine because local
paths, ports, and Codex Desktop behavior can vary.
