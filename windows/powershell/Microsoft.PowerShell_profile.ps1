# PowerShell 7 profile, the Windows counterpart of shared/zshrc.
# Linked to Documents\PowerShell\Microsoft.PowerShell_profile.ps1 by ..\link.ps1.

$env:EDITOR = "nvim"
$env:EZA_CONFIG_DIR = "$HOME\.config\eza"
$env:PATH = "$HOME\.dotnet\tools;$env:PATH"

# vi keys on the command line (zshrc: set -o vi)
Set-PSReadLineOption -EditMode Vi -ViModeIndicator Cursor
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

Set-Alias vim nvim

# eza instead of Get-ChildItem (the built-in ls alias wins over functions, so drop it first)
Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
function ls { eza --icons --group-directories-first --git --git-ignore @args }

# Docker
function dcb { docker compose build @args }
function dcu { docker compose up -d @args }
function dcd { docker compose down @args }
function dcdv { docker compose down -v @args }

# git helpers
function current_branch { git symbolic-ref --quiet --short HEAD }
function current_directory { git rev-parse --show-prefix }

Invoke-Expression (&starship init powershell)
