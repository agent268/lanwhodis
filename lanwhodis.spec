# PyInstaller spec: one folder holding LanWhodis.exe (GUI, no console) and lanwhodis-cli.exe (console), sharing libs.
# Build with scripts/build.ps1 (Windows) or scripts/build.sh (Linux/SteamOS).
import sys
from PyInstaller.utils.hooks import collect_data_files, collect_submodules

ICON = "lanwhodis/gui/assets/app/lanwhodis.ico" if sys.platform == "win32" else None

# Package data (OUI/PEN tables, rules, Recog, catalog, QML, icons) is read via importlib.resources / __file__.
datas = collect_data_files("lanwhodis")
hidden = collect_submodules("lanwhodis")

# Qt modules the app never touches; WebEngine alone is hundreds of MB.
EXCLUDES = [
    "PySide6.QtWebEngineCore", "PySide6.QtWebEngineWidgets", "PySide6.QtWebEngineQuick", "PySide6.QtPdf",
    "PySide6.QtPdfWidgets", "PySide6.QtDesigner", "PySide6.QtQuick3D", "PySide6.QtCharts", "PySide6.QtDataVisualization",
    "PySide6.QtMultimedia", "PySide6.QtMultimediaWidgets", "PySide6.Qt3DCore", "PySide6.QtSql", "PySide6.QtTest",
    "PySide6.QtBluetooth", "PySide6.QtNfc", "PySide6.QtSensors", "PySide6.QtSerialPort", "PySide6.QtLocation",
    "PySide6.QtPositioning", "PySide6.QtRemoteObjects", "PySide6.QtScxml", "PySide6.QtSpatialAudio", "PySide6.QtGraphs",
    "tkinter", "pytest",
]

def analysis(script):
    return Analysis([script], pathex=["."], datas=datas, hiddenimports=hidden, excludes=EXCLUDES, noarchive=False)

gui_a = analysis("scripts/gui_entry.py")
cli_a = analysis("scripts/cli_entry.py")
MERGE((gui_a, "LanWhodis", "LanWhodis"), (cli_a, "lanwhodis-cli", "lanwhodis-cli"))

gui_exe = EXE(PYZ(gui_a.pure), gui_a.scripts, [], exclude_binaries=True, name="LanWhodis", console=False, icon=ICON)
cli_exe = EXE(PYZ(cli_a.pure), cli_a.scripts, [], exclude_binaries=True, name="lanwhodis-cli", console=True, icon=ICON)

coll = COLLECT(gui_exe, gui_a.binaries, gui_a.datas, cli_exe, cli_a.binaries, cli_a.datas, name="LanWhodis")
