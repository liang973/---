# Application Evidence

## Project

Codex CPA Connector is a small automation project for connecting Codex Desktop to a local
CLIProxyAPI endpoint.

Repository target: `https://github.com/liang973/---`

## Problem

The current workflow involves multiple AI coding tools, including Codex, Claude Code, and
CLIProxyAPI. These tools can share a local OpenAI-compatible endpoint, but the Codex Desktop
config still needs to be edited correctly. Manual edits are easy to get wrong and can break
an otherwise working local proxy setup.

## Result

The project provides a PowerShell script that:

- backs up the Codex config before any change;
- replaces or inserts `openai_base_url`;
- points Codex Desktop to `http://127.0.0.1:8317/v1` by default;
- performs a lightweight endpoint check;
- includes local tests that run against temporary files only.

## Agent Involvement

Codex helped with:

- inspecting the local CLIProxyAPI project direction;
- turning a manual config repair step into a reusable script;
- writing a small test harness before implementation;
- drafting the README and application text;
- preparing the project for GitHub evidence submission.

## Verification

Command:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

Observed output:

```text
All tests passed.
```

## Limitations

This repository does not include OAuth tokens, account files, API keys, or private Codex
configuration. It demonstrates the workflow and safety model, not a hosted production
service.
