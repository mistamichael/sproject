@echo off
REM ================================================================
REM SPROJECT - Windows-Version bauen (PyInstaller)
REM Ergebnis: dist\sproject\sproject.exe und dist\sproject-windows.zip
REM ================================================================

CALL "%~dp0setenv.bat"
if not exist "%PROJECT%\.venv\Scripts\python.exe" (
    echo ERROR: .venv fehlt - zuerst bin\install_py.bat ausfuehren
    exit /b 1
)

pushd "%PROJECT%"
".venv\Scripts\python.exe" -m pip install -q pyinstaller
if errorlevel 1 ( popd & exit /b 1 )

".venv\Scripts\python.exe" -m PyInstaller packaging\sproject.spec --noconfirm --distpath dist --workpath build
if errorlevel 1 ( popd & exit /b 1 )

REM Installationsskripte fuer den moncapro-Server neben sproject.exe
copy /y packaging\install_moncapro.bat dist\sproject\ >nul
copy /y packaging\install_moncapro.ps1 dist\sproject\ >nul

powershell -NoProfile -Command "Compress-Archive -Path dist\sproject -DestinationPath dist\sproject-windows.zip -Force"
echo Fertig: %PROJECT%\dist\sproject-windows.zip
popd
