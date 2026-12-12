# #2784: Ctrl+V outside the Script Editor must not run clipboard text as Python.
# With plain text that is not an existing file path on the clipboard, pasting into a panel that does
# not handle Ctrl+V used to call interpretPythonScript from Gui::keyPressEvent.
import NatronGuiTest
from natrontest import *

QtCore, QtGui, QtWidgets = qt_modules()

MARKER = "natronTestCtrlV2784"
# Side-effecting script: without the fix, Gui::keyPressEvent runs this and sets the marker.
SCRIPT = "%s = 1" % MARKER

# Clear any previous marker from another test in the same process
import __main__
if hasattr(__main__, MARKER):
    delattr(__main__, MARKER)

QtWidgets.QApplication.clipboard().setText(SCRIPT)

# Viewer does not handle Ctrl+V; the event reaches Gui::keyPressEvent.
NatronGuiTest.sendKey("Viewer1", "Ctrl+V")
wait_idle()

check(not hasattr(__main__, MARKER),
      "Ctrl+V outside the Script Editor ran clipboard text as Python (%s=%r)"
      % (MARKER, getattr(__main__, MARKER, None)))
