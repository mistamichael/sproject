<#
.SYNOPSIS
    moncapro-Server installieren (MCP für Claude und andere KI-Assistenten).
    Install the moncapro server (MCP for Claude and other AI assistants).
.DESCRIPTION
    1. Prüft Python >= 3.12 (py-Launcher oder python im PATH); fehlt es, Angebot zur Installation per winget
    2. Installiert moncapro mit pip (Benutzer-Installation, keine Adminrechte)
    3. Prüft den MCP-Server
    4. Trägt den Server in Claude Code ein, falls Claude Code installiert ist
    Aufruf: Rechtsklick > "Mit PowerShell ausführen" oder
        powershell -ExecutionPolicy Bypass -File install_moncapro.ps1
    Doku: https://github.com/mistamichael/sproject/blob/main/doc/de/ki-mit-windows-version.md
#>
param(
    [switch]$NoPause   # am Ende nicht auf Enter warten (für Skripte)
)

$Package = 'moncapro[all]>=0.2,<0.3'
$Url = 'http://127.0.0.1:8765/mcp'
$De = (Get-UICulture).TwoLetterISOLanguageName -eq 'de'

function Write-Msg([string]$de, [string]$en, [string]$color = 'Gray') {
    Write-Host ($(if ($De) { $de } else { $en })) -ForegroundColor $color
}

function Exit-Script([int]$code) {
    if (-not $NoPause) { Read-Host ($(if ($De) { 'Enter zum Beenden' } else { 'Press Enter to exit' })) | Out-Null }
    exit $code
}

function Test-Python([string]$exe, [string[]]$prefix) {
    # True, wenn exe (+ prefix) ein Python >= 3.12 ist. Der Store-Platzhalter "python" fällt hier heraus.
    if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) { return $false }
    try {
        & $exe @prefix -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)' 2>$null | Out-Null
        return $LASTEXITCODE -eq 0
    } catch { return $false }
}

Write-Host ''
Write-Msg '=== moncapro-Server installieren ===' '=== Install moncapro server ===' 'Cyan'
Write-Host ''

# --- 1. Python suchen ---------------------------------------------------
$Py = $null
foreach ($candidate in @(@{ Exe = 'py'; Prefix = @('-3') }, @{ Exe = 'python'; Prefix = @() })) {
    if (Test-Python $candidate.Exe $candidate.Prefix) { $Py = $candidate; break }
}

if (-not $Py) {
    Write-Msg 'Python 3.12 oder höher nicht gefunden.' 'Python 3.12 or higher not found.' 'Red'
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $answer = Read-Host ($(if ($De) { 'Python 3.12 jetzt mit winget installieren? (j/n)' } else { 'Install Python 3.12 with winget now? (y/n)' }))
        if ($answer -match '^[jy]') {
            winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements
            Write-Msg 'Python installiert. Bitte ein NEUES PowerShell-Fenster öffnen und dieses Skript erneut starten.' `
                      'Python installed. Please open a NEW PowerShell window and run this script again.' 'Yellow'
            Exit-Script 0
        }
    }
    Write-Msg 'Python installieren: winget install Python.Python.3.12' 'Install Python: winget install Python.Python.3.12'
    Write-Msg 'oder https://www.python.org/downloads/ ("Add python.exe to PATH" anhaken)' `
              'or https://www.python.org/downloads/ (tick "Add python.exe to PATH")'
    Write-Msg 'Danach ein neues Fenster öffnen und dieses Skript erneut starten.' 'Then open a new window and run this script again.'
    Exit-Script 1
}

$PyExe = $Py.Exe
$PyPrefix = $Py.Prefix
$Version = (& $PyExe @PyPrefix --version 2>&1) -join ' '
Write-Host "[OK] $Version  ($PyExe $($PyPrefix -join ' '))" -ForegroundColor Green

# --- 2. moncapro installieren -------------------------------------------
Write-Host ''
Write-Msg "Installiere $Package ..." "Installing $Package ..."
& $PyExe @PyPrefix -m pip install --upgrade --disable-pip-version-check $Package
if ($LASTEXITCODE -ne 0) {
    Write-Msg '[FEHLER] pip konnte moncapro nicht installieren.' '[ERROR] pip failed to install moncapro.' 'Red'
    Exit-Script 1
}

# --- 3. Server prüfen ---------------------------------------------------
& $PyExe @PyPrefix -m moncapro.mcp --help 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Msg '[FEHLER] moncapro.mcp startet nicht.' '[ERROR] moncapro.mcp does not start.' 'Red'
    Exit-Script 1
}
Write-Msg '[OK] moncapro-Server installiert' '[OK] moncapro server installed' 'Green'

# --- 4. Claude Code (optional) ------------------------------------------
if (Get-Command claude -ErrorAction SilentlyContinue) {
    claude mcp get moncapro 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Msg '[OK] Claude Code kennt moncapro bereits' '[OK] moncapro already registered in Claude Code' 'Green'
    } else {
        claude mcp add --transport http --scope user moncapro $Url 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Msg "[OK] In Claude Code eingetragen: moncapro = $Url" "[OK] Registered in Claude Code: moncapro = $Url" 'Green'
        } else {
            Write-Msg '[--] Eintrag in Claude Code fehlgeschlagen' '[--] Could not register in Claude Code' 'Yellow'
        }
    }
} else {
    Write-Msg '[--] Claude Code nicht gefunden - Eintrag übersprungen' '[--] Claude Code not found - skipped'
}

Write-Host ''
Write-Msg 'Fertig. Server starten:' 'Done. Start the server:' 'Cyan'
Write-Host "    $PyExe $($PyPrefix -join ' ') -m moncapro.mcp --http".Replace('  ', ' ')
Write-Msg 'oder in sproject.exe: Server > Mit moncapro-Server verbinden > Ja' 'or in sproject.exe: Server > Connect to moncapro server > Yes'
Write-Host ''
Exit-Script 0
