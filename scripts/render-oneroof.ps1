# Runs the Render CLI against an isolated ONEROOF profile.
#
# Why: an inherited RENDER_API_KEY takes precedence over `render login`, and the
# default profile on the builder's machine belongs to a different workspace.
# This wrapper gives ONEROOF its own config directory and strips any inherited
# RENDER_API_KEY unless ONEROOF_RENDER_API_KEY is explicitly provided.
#
# Usage:
#   .\scripts\render-oneroof.ps1 login
#   .\scripts\render-oneroof.ps1 workspace current -o json
#   .\scripts\render-oneroof.ps1 services list -o json
#
# Optional overrides:
#   ONEROOF_RENDER_CLI_CONFIG_DIR  where this profile is stored (default: ~/.render-oneroof)
#   ONEROOF_RENDER_API_KEY         scoped API key for non-interactive automation only

$ErrorActionPreference = 'Stop'

if (-not (Get-Command render -ErrorAction SilentlyContinue)) {
    Write-Error "Render CLI was not found on PATH. Install it, then run this script again."
    exit 127
}

if ($env:ONEROOF_RENDER_CLI_CONFIG_DIR) {
    $configDir = $env:ONEROOF_RENDER_CLI_CONFIG_DIR
} else {
    $configDir = Join-Path $HOME '.render-oneroof'
}

New-Item -ItemType Directory -Force -Path $configDir | Out-Null
$env:RENDER_CLI_CONFIG_DIR = $configDir

# Drop the machine/user-level key so it cannot silently select another workspace.
Remove-Item Env:RENDER_API_KEY -ErrorAction SilentlyContinue

# Opt-in only: a scoped API key explicitly intended for ONEROOF automation.
if ($env:ONEROOF_RENDER_API_KEY) {
    $env:RENDER_API_KEY = $env:ONEROOF_RENDER_API_KEY
    Write-Host "Using ONEROOF_RENDER_API_KEY for this command (interactive login is bypassed)." -ForegroundColor Yellow
}

$renderArgs = @($args)
if ($renderArgs.Count -eq 0) {
    $renderArgs = @('--help')
}

& render @renderArgs
exit $LASTEXITCODE
