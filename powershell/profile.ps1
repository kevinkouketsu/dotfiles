# PowerShell profile, loaded from $PROFILE by install.ps1.
# Keep this file ASCII-only: Windows PowerShell 5.1 misreads non-ASCII without a BOM.

$DotfilesDir = Split-Path $PSScriptRoot -Parent

# --- Path --------------------------------------------------------------------
$wingetLinks = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links'
if ((Test-Path $wingetLinks) -and ($env:PATH -notlike "*$wingetLinks*")) {
    $env:PATH = "$wingetLinks;$env:PATH"
}

# --- History and line editing (PSReadLine) -----------------------------------
if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine
    Set-PSReadLineOption -HistoryNoDuplicates -MaximumHistoryCount 50000
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Ctrl+Backspace -Function BackwardKillWord

    # Grey ghost text from history; needs PSReadLine 2.1+ (ships with PowerShell 7)
    if ((Get-Module PSReadLine).Version -ge [version]'2.1.0') {
        Set-PSReadLineOption -PredictionSource History
    }
}

# --- Tools (each one only if installed) --------------------------------------
if (Get-Command starship -ErrorAction SilentlyContinue) {
    $env:STARSHIP_CONFIG = Join-Path $DotfilesDir 'starship.windows.toml'
    Invoke-Expression (& starship init powershell)
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- Aliases (functions, because aliases cannot carry arguments) -------------
function gs { git status @args }
function gd { git diff @args }
function gl { git log --oneline --graph --decorate -20 @args }
function gp { git push @args }
function gc { git commit @args }
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function reload { . $PROFILE }

if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ls { eza --icons --group-directories-first @args }
    function ll { eza --icons --group-directories-first -la @args }
    function lt { eza --icons --group-directories-first --tree --level=2 @args }
}
