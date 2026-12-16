"""Einstiegspunkt der Windows-Version (PyInstaller).

Setzt die PV_*/MONCAPRO_*-Variablen, die sonst bin/setenv.bat liefert: Konfiguration und Beispiele
liegen im Bundle, Arbeitsdateien unter %LOCALAPPDATA%\\sproject.
"""

import os
import sys
from pathlib import Path


def _setup_env() -> None:
    base = Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent.parent))
    home = Path(os.environ.get("LOCALAPPDATA", Path.home())) / "sproject"
    env = {
        "PV_CFG": base / "cfg",
        "PV_THEMES": base / "cfg" / "themes",
        "PV_EXAMPLES": base / "examples",
        "PV_DATA": home / "data",
        "PV_LOG": home / "log",
        "PV_RESULTS": home / "results",
        "PV_WORK": home / "work",
    }
    for key, path in env.items():
        os.environ.setdefault(key, str(path))
    for key in ("DATA", "LOG", "RESULTS", "WORK"):
        os.environ.setdefault(f"MONCAPRO_{key}", os.environ[f"PV_{key}"])
        Path(os.environ[f"PV_{key}"]).mkdir(parents=True, exist_ok=True)


if __name__ == "__main__":
    _setup_env()
    from gui.app import main

    main()
