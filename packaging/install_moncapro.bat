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
