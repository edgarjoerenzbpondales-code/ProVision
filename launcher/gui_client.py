#!/usr/bin/env python3
"""
ProVision OS — Frontend GUI Client
==================================
1. Initialize PyQt6 application.
2. Launch QWebEngineView pointing to localhost:5000.
3. Lock window size to 1024x600 and enforce fullscreen mode.
"""
import sys
import os

from PyQt6.QtWidgets import QApplication, QMainWindow
from PyQt6.QtWebEngineWidgets import QWebEngineView
from PyQt6.QtCore import QUrl, Qt

class WebAppWindow(QMainWindow):
    """PyQt6 Frame container rendering the Flask companion web app."""

    def __init__(self, url: str):
        super().__init__()
        self.setWindowTitle("ProVision OS")
        self.resize(1024, 600)

        # Set up QWebEngineView
        self.browser = QWebEngineView()
        self.browser.setUrl(QUrl(url))
        self.setCentralWidget(self.browser)

        # Start in fullscreen mode
        self.showFullScreen()

    def keyPressEvent(self, event):
        """Ignore F11 or Escape keypresses to lock fullscreen mode."""
        if event.key() == Qt.Key.Key_F11 or event.key() == Qt.Key.Key_Escape:
            event.accept()  # Consume event, preventing exiting fullscreen
        else:
            super().keyPressEvent(event)


def main():
    url = "http://localhost:5000/"
    app = QApplication(sys.argv)

    # Launch wrapped web app container
    win = WebAppWindow(url)
    win.show()

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
