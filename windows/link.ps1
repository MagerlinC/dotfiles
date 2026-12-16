# Symlink every entry in links.txt into place (the Windows counterpart of cachyos/link.sh).
#
# If a real (non-symlink) file or folder already sits where a link should go,
# it is moved to ~\.dotfiles-backup\<timestamp>\ first, so nothing is lost.
#
#   .\link.ps1        link everything in links.txt
#   .\link.ps1 -D     remove the links again (leaves the repo files alone)
#
# Creating symlinks needs Developer Mode (Settings -> System -> For developers) or an admin shell.
param([switch]$D)
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$BackupDir = Join-Path $HOME ".dotfiles-backup\$(Get-Date -Format yyyyMMdd-HHmmss)"

function Test-CanSymlink {
    $devMode = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -ErrorAction SilentlyContinue
    if ($devMode.AllowDevelopmentWithoutDevLicense -eq 1) { return $true }
    $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# links.txt destination -> absolute path
function Resolve-Dest([string]$dest) {
    if ($dest.StartsWith("{Documents}")) {
        return [Environment]::GetFolderPath("MyDocuments") + $dest.Substring("{Documents}".Length)
    }
    if ($dest.StartsWith("%")) { return [Environment]::ExpandEnvironmentVariables($dest) }
    return Join-Path $HOME $dest
}

# Delete a symlink without touching what it points to
# (Remove-Item on a directory link can recurse into the target on Windows PowerShell 5.1).
function Remove-Link([string]$path) {
    $item = Get-Item -LiteralPath $path -Force
    if ($item.PSIsContainer) { [IO.Directory]::Delete($path) } else { [IO.File]::Delete($path) }
}

$links = Get-Content (Join-Path $PSScriptRoot "links.txt") |
    ForEach-Object { ($_ -replace "#.*", "").Trim() } |
    Where-Object { $_ } |
    ForEach-Object {
        $src, $dest = $_ -split "\s+", 2
        [pscustomobject]@{ Src = Join-Path $RepoRoot ($src -replace "/", "\"); Dest = Resolve-Dest $dest }
    }

if ($D) {
    foreach ($l in $links) {
        $item = Get-Item -LiteralPath $l.Dest -Force -ErrorAction SilentlyContinue
        if ($item -and $item.LinkType) { Remove-Link $l.Dest; Write-Host "UNLINK: $($l.Dest)" }
    }
    exit 0
}

if (-not (Test-CanSymlink)) {
    Write-Error "Creating symlinks needs Developer Mode (Settings -> System -> For developers) or an admin shell."
}

foreach ($l in $links) {
    if (-not (Test-Path -LiteralPath $l.Src)) { Write-Error "links.txt: $($l.Src) not found" }

    $existing = Get-Item -LiteralPath $l.Dest -Force -ErrorAction SilentlyContinue
    if ($existing -and $existing.LinkType) {
        Remove-Link $l.Dest
    } elseif ($existing) {
        $backup = Join-Path $BackupDir ($l.Dest -replace "^[A-Za-z]:\\", "")
        New-Item -ItemType Directory -Force (Split-Path -Parent $backup) | Out-Null
        Move-Item -LiteralPath $l.Dest $backup
        Write-Host "backed up $($l.Dest) -> $backup"
    }

    New-Item -ItemType Directory -Force (Split-Path -Parent $l.Dest) | Out-Null
    # mklink rather than New-Item -ItemType SymbolicLink: Windows PowerShell 5.1 ignores Developer Mode.
    $flags = @(if ((Get-Item -LiteralPath $l.Src).PSIsContainer) { "/D" })
    cmd /c mklink @flags $l.Dest $l.Src | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Error "mklink failed for $($l.Dest)" }
    Write-Host "LINK: $($l.Dest) => $($l.Src)"
}

Write-Host "==> Linked $($links.Count) configs"
