# Windows setup: installs the CLI tools with winget and wires up the PowerShell profile.
#
# Run from PowerShell:   .\install.ps1
# Run from Git Bash:     powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1
# (install.sh does the Git Bash side and calls this script with -PackagesOnly.)

param(
    # Only install packages; skip the PowerShell profile setup
    [switch]$PackagesOnly
)

$ErrorActionPreference = 'Stop'
$DotfilesDir = $PSScriptRoot

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget not found. Install "App Installer" from the Microsoft Store and retry.'
}

# --- Install packages --------------------------------------------------------
$packages = @(
    'Starship.Starship',
    'junegunn.fzf',
    'ajeetdsouza.zoxide',
    'eza-community.eza',
    'sharkdp.bat',
    'DEVCOM.JetBrainsMonoNerdFont'
)

Write-Host '==> Installing tools via winget...'
foreach ($id in $packages) {
    $installed = winget list --id $id --exact --accept-source-agreements 2>$null | Select-String -SimpleMatch $id
    if ($installed) {
        Write-Host "    $id already installed"
        continue
    }
    Write-Host "    Installing $id..."
    winget install --id $id --exact --silent --source winget `
        --accept-package-agreements --accept-source-agreements
}

if ($PackagesOnly) {
    Write-Host '==> Packages done.'
    return
}

# --- PowerShell profile ------------------------------------------------------
# The profile only dot-sources the file in this repo, so the repo stays the
# source of truth (no symlinks, which need admin or developer mode on Windows).
# $PROFILE.CurrentUserCurrentHost differs between Windows PowerShell 5.1 and
# PowerShell 7, so the loader is written for whichever one is running.
$marker = '# dotfiles-loader'
$loader = ". '$DotfilesDir\powershell\profile.ps1' $marker"

$profilePath = $PROFILE.CurrentUserCurrentHost
New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null

Write-Host "==> Wiring PowerShell profile: $profilePath"
if (Test-Path $profilePath) {
    $existing = Get-Content $profilePath -Raw
    if ($existing -notmatch [regex]::Escape($marker)) {
        Copy-Item $profilePath "$profilePath.backup" -Force
        Write-Host '    Backed up existing profile to .backup'
        Add-Content -Path $profilePath -Value "`n$loader"
    } else {
        Write-Host '    Loader already present'
    }
} else {
    Set-Content -Path $profilePath -Value $loader
}

Write-Host ''
Write-Host '==> Done! Open a new terminal. Set your terminal font to "JetBrainsMono Nerd Font"'
Write-Host '    (Windows Terminal: Settings > Profiles > Appearance > Font face) to see the prompt icons.'
