# Projekte mit KI aufbauen – Windows-Version (sproject.exe)

Ein KI-Assistent wie Claude baut Ihr Projekt über den **moncapro-Server** auf. sproject.exe zeigt live, was
die KI ändert. Der Server spricht das offene Protokoll MCP (Model Context Protocol). Deshalb funktioniert er
mit Claude und mit anderen MCP-fähigen Assistenten, etwa GitHub Copilot, Gemini CLI oder lokalen Modellen in
LM Studio.

Der Server ist nicht in der .exe enthalten. Sie installieren ihn einmal – am einfachsten mit dem
Installationsskript neben `sproject.exe`.

> English version: [doc/en/ai-with-windows-version.md](../en/ai-with-windows-version.md)

```text
KI-Assistent (Claude Code, Copilot, Gemini CLI …) ──┐
                                                    ├──►  moncapro-Server  http://127.0.0.1:8765/mcp
sproject.exe ───────────────────────────────────────┘     (hält das Projekt)
```

Der Server hält genau ein Projekt. KI-Assistent und sproject.exe sind Clients und sehen denselben Stand.
Der Server lauscht nur auf `127.0.0.1` – nur Ihr eigener Rechner erreicht ihn.

## 1. Einmalig: Server installieren

### Variante A: automatisch mit dem Installationsskript (empfohlen)

Im Ordner von `sproject.exe` liegen zwei gleichwertige Skripte. Starten Sie eines davon:

| Skript | Start |
| --- | --- |
| `install_moncapro.bat` | Doppelklick |
| `install_moncapro.ps1` | Rechtsklick → *Mit PowerShell ausführen*, oder `powershell -ExecutionPolicy Bypass -File install_moncapro.ps1` |

Das Skript

1. prüft, ob Python 3.12 oder höher installiert ist. Fehlt Python, nennt es den Installationsweg; das
   PowerShell-Skript bietet die Installation per winget direkt an.
2. installiert moncapro mit pip – als Benutzer-Installation, ohne Adminrechte.
3. prüft, ob der MCP-Server startet.
4. trägt den Server in Claude Code ein, falls Claude Code installiert ist.

Fehlen die Skripte in Ihrem Download (ältere Versionen), laden Sie sie hier:
[install_moncapro.bat](https://raw.githubusercontent.com/mistamichael/sproject/main/packaging/install_moncapro.bat) ·
[install_moncapro.ps1](https://raw.githubusercontent.com/mistamichael/sproject/main/packaging/install_moncapro.ps1)
(Rechtsklick → *Link speichern unter*).

Windows warnt beim ersten Start eventuell vor einer Datei aus dem Internet. Lesen Sie den Quelltext unten und
bestätigen Sie dann mit *Trotzdem ausführen*.

<details>
<summary><b>Quelltext: install_moncapro.bat</b></summary>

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
<summary><b>Quelltext: install_moncapro.ps1</b></summary>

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

### Variante B: von Hand

**Python prüfen.** Öffnen Sie eine Eingabeaufforderung (Windows-Taste, `cmd` eingeben, Enter):

```bat
py --version
```

Zeigt Windows `Python 3.12` oder höher, geht es mit moncapro weiter. Sonst installieren Sie Python – mit
`winget install Python.Python.3.12` oder mit dem Installer von [python.org/downloads](https://www.python.org/downloads/).
Setzen Sie dort im ersten Fenster den Haken bei **„Add python.exe to PATH“**. Öffnen Sie danach eine neue
Eingabeaufforderung.

**moncapro installieren und prüfen:**

```bat
py -m pip install "moncapro[all]>=0.2,<0.3"
py -m moncapro.mcp --help
```

Der erste Befehl installiert den Server mit allen Zusatzfunktionen (MCP, Excel, Diagramme). Die
Versionsangabe passt zur aktuellen sproject.exe. Zeigt der zweite Befehl die Hilfe mit `--http`, `--port` und
`--project`, ist der Server installiert.

Meldet pip *„The script moncapro-mcp.exe is installed in '…\Scripts' which is not on PATH“*, findet Windows den
Befehl `moncapro-mcp` nicht. Das ist kein Fehler: Nutzen Sie dann überall `py -m moncapro.mcp` statt
`moncapro-mcp`.

**Aktualisieren:** Installationsskript erneut starten oder
`py -m pip install --upgrade "moncapro[all]>=0.2,<0.3"`.

## 2. Server starten

**Aus sproject.exe:** Menü **Server → Mit moncapro-Server verbinden …**, Host und Port bestätigen. Läuft noch
kein Server, fragt die GUI „Jetzt starten?“. Mit *Ja* öffnet sich ein eigenes Server-Fenster, und die GUI
verbindet sich. Der Server speichert dann relative Pfade in `%LOCALAPPDATA%\sproject\work`.
Ältere sproject.exe können den Server noch nicht selbst starten – dann von Hand wie unten.

**Oder von Hand** im Ordner, in dem die KI Projektdateien speichern soll:

```bat
cd %USERPROFILE%\Documents\projekte
py -m moncapro.mcp --http
```

Das Fenster zeigt die Adresse `http://127.0.0.1:8765/mcp`. Lassen Sie es offen, solange Sie arbeiten.
Strg+C beendet den Server. Port belegt? Dann läuft schon ein Server – oder Sie wählen einen anderen:
`py -m moncapro.mcp --http --port 8766`.

Der Server läuft weiter, wenn Sie sproject.exe schließen. So kann die KI ohne GUI weiterarbeiten.

## 3. KI-Assistent verbinden

Jeder MCP-fähige Assistent verbindet sich mit derselben Adresse: `http://127.0.0.1:8765/mcp`
(Transport *Streamable HTTP*). Wie gut ein Projekt gelingt, hängt vom Modell ab: Der Aufbau braucht viele
Werkzeugaufrufe nacheinander. Große Modelle wie Claude schaffen das zuverlässig; kleine lokale Modelle
scheitern daran eher.

### Claude Code (empfohlen)

Sie brauchen ein Claude-Abo oder einen API-Zugang. Installation, zum Beispiel mit winget:

```bat
winget install Anthropic.ClaudeCode
```

Weitere Wege und Systemvoraussetzungen: [Claude Code – Einrichtung](https://code.claude.com/docs/de/setup).

Das Installationsskript trägt den Server automatisch ein. Von Hand:

```bat
claude mcp add --transport http --scope user moncapro http://127.0.0.1:8765/mcp
```

Starten Sie Claude Code und prüfen Sie mit `/mcp`, dass `moncapro` verbunden ist.
Lief der Server beim Start von Claude Code noch nicht, verbinden Sie in `/mcp` neu.

### Andere Assistenten

| Assistent | Eintrag |
| --- | --- |
| **GitHub Copilot** (VS Code) | `.mcp.json` im Arbeitsordner oder über *MCP: Add Server* → *HTTP*: `{"mcpServers": {"moncapro": {"type": "http", "url": "http://127.0.0.1:8765/mcp"}}}` |
| **Gemini CLI** | `settings.json` (Benutzer: `%USERPROFILE%\.gemini\settings.json`): `{"mcpServers": {"moncapro": {"httpUrl": "http://127.0.0.1:8765/mcp"}}}` |
| **LM Studio** (lokale Modelle, ab 0.3.17) | Reiter *Program* → *Install* → *Edit mcp.json*: `{"mcpServers": {"moncapro": {"url": "http://127.0.0.1:8765/mcp"}}}` |
| **weitere** (Cursor, Codex CLI, Claude Desktop …) | als MCP-Server mit Streamable HTTP und obiger URL eintragen – siehe Doku des Assistenten. Clients, die nur lokale Befehle (stdio) starten, brauchen eine Brücke wie `mcp-remote`. |

Je Port läuft genau ein Server. Mehrere Assistenten und die GUI können sich gleichzeitig mit ihm verbinden –
alle sehen dasselbe Projekt.

## 4. sproject.exe verbinden

1. `sproject.exe` starten.
2. Menü **Server → Mit moncapro-Server verbinden …**
3. Host `127.0.0.1` und Port `8765` bestätigen.

Die Statuszeile meldet „Verbunden mit moncapro-Server“. Ab jetzt erscheint jede Änderung der KI nach etwa
einer Sekunde in der GUI. Eigene Eingaben in der GUI gehen an den Server zurück.

## 5. Projekt aufbauen lassen

Bitten Sie den Assistenten zum Beispiel:

> Lies `aufgaben.xlsx` und baue daraus ein neues moncapro-Projekt mit Start am 1.2.2027. Weise die Aufgaben
> den Personen aus der Spalte „Verantwortlich“ zu. Prüfe und berechne das Projekt, nenne Endtermin und
> kritischen Pfad und speichere es als `projekt.json`.

Der Assistent liest die Excel-Datei selbst, sofern er Dateien lesen kann (Claude Code, Copilot, Gemini CLI).
Ein festes Format brauchen Sie nicht – beschreiben Sie Blätter und Spalten in der Anfrage.

## Häufige Meldungen

| Meldung | Ursache und Lösung |
| --- | --- |
| `py` wird nicht erkannt | Python fehlt oder nicht im PATH → Schritt 1, danach neue Eingabeaufforderung öffnen |
| `No module named moncapro` | moncapro nicht installiert → Schritt 1 |
| „Kein moncapro-Server installiert“ (GUI) | sproject.exe findet kein moncapro → Installationsskript starten |
| „Kein moncapro-Server unter …“ (GUI) | Server läuft nicht oder auf anderem Port → Schritt 2, Port prüfen |
| „Port 8765 ist belegt“ (Server) | Es läuft schon ein Server → diesen nutzen oder `--port` wählen |
| `moncapro` in `/mcp` fehlgeschlagen | Server nach Claude Code gestartet → in `/mcp` neu verbinden |
| „Projekt von einem anderen Client ersetzt“ | Die KI hat ein neues Projekt angelegt oder geladen. Der Server sichert den alten Stand im Unterordner `backup` |

Mehr zur KI-Schnittstelle: [moncapro – KI-Schnittstelle](https://github.com/mistamichael/moncapro/blob/main/doc/de/ki-schnittstelle.md)
