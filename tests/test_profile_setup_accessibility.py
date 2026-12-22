from __future__ import annotations

import os
import sys
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
PROJECT_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT_ROOT))

from PySide6.QtCore import Qt
from PySide6.QtTest import QTest
from PySide6.QtWidgets import QApplication

from app.core.models import SignedInUser
from app.services.runtime import AppRuntime
from app.ui.profile_setup_page import ProfileSetupPage


def move_focus(application: QApplication, source: object, key: Qt.Key, target: object) -> None:
    QTest.keyClick(source, key)
    application.processEvents()
    assert target.hasFocus(), f"Expected focus on {target.accessibleName()}"


def main() -> int:
    application = QApplication.instance() or QApplication([])
    runtime = AppRuntime()
    runtime.set_user(SignedInUser(uid="accessibility-test-user", display_name="Test User"))
    page = ProfileSetupPage(runtime)
    page.show()
    application.processEvents()
    page.prepare()
    application.processEvents()

    assert page.display_name.hasFocus()
    assert page.focusProxy() is page.display_name
    assert page.bio.tabChangesFocus() is True

    move_focus(application, page.display_name, Qt.Key.Key_Tab, page.handle)
    move_focus(application, page.handle, Qt.Key.Key_Tab, page.country)
    move_focus(application, page.country, Qt.Key.Key_Tab, page.gender)
    move_focus(application, page.gender, Qt.Key.Key_Tab, page.bio)
    move_focus(application, page.bio, Qt.Key.Key_Tab, page.save)
    move_focus(application, page.save, Qt.Key.Key_Backtab, page.bio)

    page.close()
    print("PROFILE_SETUP_ACCESSIBILITY_OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
