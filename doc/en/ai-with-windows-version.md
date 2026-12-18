# Build projects with AI – Windows version (sproject.exe)

An AI assistant such as Claude builds your project through the **moncapro server**. sproject.exe shows the
AI's changes live. The server speaks the open Model Context Protocol (MCP). So it works with Claude and with
other MCP-capable assistants, such as GitHub Copilot, Gemini CLI or local models in LM Studio.

The server is not part of the .exe. You install it once – the easiest way is the install script next to
`sproject.exe`.

> Deutsche Fassung: [doc/de/ki-mit-windows-version.md](../de/ki-mit-windows-version.md)

```text
AI assistant (Claude Code, Copilot, Gemini CLI …) ──┐
                                                    ├──►  moncapro server  http://127.0.0.1:8765/mcp
sproject.exe ───────────────────────────────────────┘     (holds the project)
```

The server holds exactly one project. The AI assistant and sproject.exe are clients and see the same state.
The server listens on `127.0.0.1` only – no other computer can reach it.

## 1. Once: install the server

### Option A: automatic, with the install script (recommended)

The `sproject.exe` folder contains two equivalent scripts. Run one of them:

| Script | How to run |
| --- | --- |
| `install_moncapro.bat` | double-click |
| `install_moncapro.ps1` | right-click → *Run with PowerShell*, or `powershell -ExecutionPolicy Bypass -File install_moncapro.ps1` |

The script

1. checks for Python 3.12 or higher. If Python is missing, it shows how to install it; the PowerShell script
   offers to install it with winget right away.
2. installs moncapro with pip – as a user install, no admin rights needed.
3. checks that the MCP server starts.
4. registers the server in Claude Code if Claude Code is installed.

If your download does not include the scripts (older versions), get them here:
[install_moncapro.bat](https://raw.githubusercontent.com/mistamichael/sproject/main/packaging/install_moncapro.bat) ·
[install_moncapro.ps1](https://raw.githubusercontent.com/mistamichael/sproject/main/packaging/install_moncapro.ps1)
(right-click → *Save link as*).

Windows may warn you about a file from the internet the first time. Read the source below, then confirm with
*Run anyway*.

<details>
<summary><b>Source: install_moncapro.bat</b></summary>

```bat
@echo off
REM ================================================================
REM moncapro-Server installieren (MCP fuer Claude und andere KI-Assistenten)
REM Install the moncapro server (MCP for Claude and other AI assistants)
REM
REM 1. Prueft Python >= 3.12 (py-Launcher oder python im PATH)
REM 2. Installiert moncapro mit pip (Benutzer-Installation, keine Adminrechte)
REM 3. Prueft den MCP-Server
REM 4. Traegt den Server in Claude Code ein, falls Claude Code installiert ist
REM Doku: https://github.com/mistamichael/sproject/blob/main/doc/de/ki-mit-windows-version.md
REM ================================================================
setlocal EnableDelayedExpansion

set "PACKAGE=moncapro[all]>=0.2,<0.3"
set "URL=http://127.0.0.1:8765/mcp"
set "PY="

echo.
echo === moncapro-Server installieren / install moncapro server ===
echo.

REM --- 1. Python suchen (erst py-Launcher, dann python) ---------------
where py >nul 2>nul
if not errorlevel 1 (
    py -3 -c "import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)" >nul 2>nul
    if not errorlevel 1 set "PY=py -3"
)
if not defined PY (
    where python >nul 2>nul
    if not errorlevel 1 (
        REM Der Store-Platzhalter "python" liefert hier einen Fehler und faellt so heraus
        python -c "import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)" >nul 2>nul
        if not errorlevel 1 set "PY=python"
    )
)
if not defined PY goto no_python

for /f "delims=" %%v in ('!PY! --version 2^>^&1') do set "PYVER=%%v"
echo [OK] !PYVER!  (!PY!)

REM --- 2. moncapro installieren --------------------------------------
echo.
REM Paketname in Anfuehrungszeichen, sonst gelten > und < als Umleitung
echo Installiere / installing "%PACKAGE%" ...
!PY! -m pip install --upgrade --disable-pip-version-check "%PACKAGE%"
if errorlevel 1 (
    echo.
    echo [FEHLER/ERROR] pip konnte moncapro nicht installieren / pip failed to install moncapro.
    goto fail
)

REM --- 3. Server pruefen ---------------------------------------------
!PY! -m moncapro.mcp --help >nul 2>nul
if errorlevel 1 (
    echo [FEHLER/ERROR] moncapro.mcp startet nicht / does not start.
    goto fail
)
echo [OK] moncapro-Server installiert / installed

REM --- 4. Claude Code (optional) ------------------------------------
where claude >nul 2>nul
if errorlevel 1 (
    echo [--] Claude Code nicht gefunden - Eintrag uebersprungen / not found - skipped
) else (
    claude mcp get moncapro >nul 2>nul
    if errorlevel 1 (
        claude mcp add --transport http --scope user moncapro %URL% >nul 2>nul
        if errorlevel 1 (
            echo [--] Eintrag in Claude Code fehlgeschlagen / could not register in Claude Code
        ) else (
            echo [OK] In Claude Code eingetragen / registered in Claude Code: moncapro = %URL%
        )
    ) else (
        echo [OK] Claude Code kennt moncapro bereits / already registered
    )
)

echo.
echo Fertig / Done. Server starten / start the server:
echo     !PY! -m moncapro.mcp --http
echo oder in sproject.exe / or in sproject.exe: Server - Connect - Yes
echo.
pause
exit /b 0

:no_python
echo [FEHLER/ERROR] Python 3.12 oder hoeher nicht gefunden / Python 3.12 or higher not found.
echo.
echo Python installieren / install Python:
echo     winget install Python.Python.3.12
echo oder / or: https://www.python.org/downloads/  ("Add python.exe to PATH" anhaken / tick)
echo.
echo Danach ein NEUES Fenster oeffnen und dieses Skript erneut starten.
echo Then open a NEW window and run this script again.
goto fail

:fail
echo.
pause
exit /b 1
```

</details>

<details>
<summary><b>Source: install_moncapro.ps1</b></summary>

```powershell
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
```

</details>

### Option B: manually

**Check Python.** Open a command prompt (Windows key, type `cmd`, Enter):

```bat
py --version
```

If Windows shows `Python 3.12` or higher, continue with moncapro. Otherwise install Python – with
`winget install Python.Python.3.12` or with the installer from [python.org/downloads](https://www.python.org/downloads/).
In its first window, tick **"Add python.exe to PATH"**. Then open a new command prompt.

**Install and check moncapro:**

```bat
py -m pip install "moncapro[all]>=0.2,<0.3"
py -m moncapro.mcp --help
```

The first command installs the server with all extras (MCP, Excel, charts). The version range matches the
current sproject.exe. If the second command shows the help text with `--http`, `--port` and `--project`, the
server is installed.

If pip reports *"The script moncapro-mcp.exe is installed in '…\Scripts' which is not on PATH"*, Windows will
not find the `moncapro-mcp` command. That is fine: use `py -m moncapro.mcp` instead of `moncapro-mcp`
everywhere.

**Update:** run the install script again, or
`py -m pip install --upgrade "moncapro[all]>=0.2,<0.3"`.

## 2. Start the server

**From sproject.exe:** menu **Server → Connect to moncapro server …**, confirm host and port. If no server is
running, the GUI asks whether to start one. *Yes* opens a separate server window, and the GUI connects. The
server then saves relative paths to `%LOCALAPPDATA%\sproject\work`.
Older versions of sproject.exe cannot start the server yet – start it manually as shown below.

**Or manually**, in the folder where the AI should save project files:

```bat
cd %USERPROFILE%\Documents\projects
py -m moncapro.mcp --http
```

The window shows the address `http://127.0.0.1:8765/mcp`. Keep it open while you work. Ctrl+C stops the
server. Port in use? A server is already running – or pick another port: `py -m moncapro.mcp --http --port 8766`.

The server keeps running when you close sproject.exe. So the AI can keep working without the GUI.

## 3. Connect an AI assistant

Every MCP-capable assistant connects to the same address: `http://127.0.0.1:8765/mcp` (transport
*Streamable HTTP*). How well a project turns out depends on the model: building one takes many tool calls in a
row. Large models such as Claude handle this reliably; small local models are more likely to fail.

### Claude Code (recommended)

You need a Claude subscription or API access. Install it, for example with winget:

```bat
winget install Anthropic.ClaudeCode
```

Other options and system requirements: [Claude Code – setup](https://code.claude.com/docs/en/setup).

The install script registers the server automatically. Manually:

```bat
claude mcp add --transport http --scope user moncapro http://127.0.0.1:8765/mcp
```

Start Claude Code and check with `/mcp` that `moncapro` is connected.
If the server was not running when Claude Code started, reconnect in `/mcp`.

### Other assistants

| Assistant | Entry |
| --- | --- |
| **GitHub Copilot** (VS Code) | `.mcp.json` in the working folder, or *MCP: Add Server* → *HTTP*: `{"mcpServers": {"moncapro": {"type": "http", "url": "http://127.0.0.1:8765/mcp"}}}` |
| **Gemini CLI** | `settings.json` (user: `%USERPROFILE%\.gemini\settings.json`): `{"mcpServers": {"moncapro": {"httpUrl": "http://127.0.0.1:8765/mcp"}}}` |
| **LM Studio** (local models, 0.3.17 or later) | *Program* tab → *Install* → *Edit mcp.json*: `{"mcpServers": {"moncapro": {"url": "http://127.0.0.1:8765/mcp"}}}` |
| **others** (Cursor, Codex CLI, Claude Desktop …) | add an MCP server with Streamable HTTP and the URL above – see the assistant's docs. Clients that can only launch local commands (stdio) need a bridge such as `mcp-remote`. |

One server runs per port. Several assistants and the GUI can connect at the same time – they all see the same
project.

## 4. Connect sproject.exe

1. Start `sproject.exe`.
2. Menu **Server → Connect to moncapro server …**
3. Confirm host `127.0.0.1` and port `8765`.

The status bar reports "Connected to moncapro server". From now on, every change the AI makes shows up in the
GUI after about one second. Your own edits in the GUI go back to the server.

## 5. Let the AI build the project

Ask the assistant, for example:

> Read `tasks.xlsx` and build a new moncapro project starting on 1 February 2027. Assign each task to the
> person in the "Owner" column. Validate and calculate the project, tell me the end date and the critical
> path, and save it as `project.json`.

The assistant reads the Excel file itself if it can read files (Claude Code, Copilot, Gemini CLI). No fixed
format is needed – describe sheets and columns in your request.

## Common messages

| Message | Cause and fix |
| --- | --- |
| `py` is not recognized | Python missing or not on PATH → step 1, then open a new command prompt |
| `No module named moncapro` | moncapro not installed → step 1 |
| "No moncapro server is installed" (GUI) | sproject.exe cannot find moncapro → run the install script |
| "No moncapro server at …" (GUI) | Server not running or on another port → step 2, check the port |
| "Port 8765 ist belegt" (server, port in use) | A server is already running → use it or choose `--port` |
| `moncapro` failed in `/mcp` | Server started after Claude Code → reconnect in `/mcp` |
| "Project replaced by another client" | The AI created or loaded a new project. The server saves the old state in the `backup` subfolder |

More on the AI interface: [moncapro – AI interface](https://github.com/mistamichael/moncapro/blob/main/doc/en/ai-interface.md)
