# AI OS Dashboard — public distribution

A local, no-server dashboard for any **AI OS** computer. It reads your `~/.claude`
config, project folders, git state, and Claude Code transcripts (all read-only) and
generates one self-contained `dashboard.html` — project overview, drift-vs-template,
memory browser, and per-model token usage.

This repo is the **public distribution mirror**: code only, clean history. It is the
repo the AI OS machine layer (`github.com/hawlen/ai-os`) clones onto each PC. Active
development happens in a separate private repo; this mirror is snapshotted from it.

## Install (automatic)

Run the AI OS machine-layer bootstrap — it clones this repo to `~\ai-os-dashboard`
and creates an **AI OS Dashboard** desktop shortcut. Re-running the bootstrap
fast-forwards the clone and refreshes the shortcut. Override the clone location with
the `AI_OS_DASHBOARD_DIR` environment variable.

## Run manually

```powershell
# generate + open
powershell -NoProfile -ExecutionPolicy Bypass -File .\generate.ps1

# or create the desktop shortcut yourself
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

The shortcut regenerates `dashboard.html` fresh on each click, then opens it (Chrome
if present, otherwise your default browser).

## Requirements

Windows + PowerShell 5.1. No admin rights; everything is read-only except the
generated `dashboard.html` (git-ignored) and the desktop shortcut.

## Tests

```powershell
Invoke-Pester -Path tests
```
