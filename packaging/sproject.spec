# PyInstaller-Spec für die Windows-Version. Aufruf: bin\build_exe.bat (aus dem Projektordner)
import os

from PyInstaller.utils.hooks import collect_data_files, collect_submodules

ROOT = os.path.abspath(os.path.join(SPECPATH, ".."))

datas = [
    (os.path.join(ROOT, "cfg"), "cfg"),
    (os.path.join(ROOT, "examples", "de"), "examples/de"),
    (os.path.join(ROOT, "examples", "en"), "examples/en"),
    (os.path.join(ROOT, "gui", "images"), "gui/images"),
    (os.path.join(ROOT, "LICENSE"), "."),
]
datas += collect_data_files("moncapro")
datas += collect_data_files("plotly")

hiddenimports = collect_submodules("moncapro") + collect_submodules("gui")

a = Analysis(
    [os.path.join(SPECPATH, "sproject_launcher.py")],
    pathex=[ROOT],
    datas=datas,
    hiddenimports=hiddenimports,
)
pyz = PYZ(a.pure)
exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name="sproject",
    console=False,
)
coll = COLLECT(exe, a.binaries, a.datas, name="sproject")
