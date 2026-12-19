"""PyInstaller entry point for the GUI (the installed `lanwhodis-gui` script isn't importable as a file)."""
import sys

from lanwhodis.gui.app import main

sys.exit(main())
