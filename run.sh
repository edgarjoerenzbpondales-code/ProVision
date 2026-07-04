#!/usr/bin/env bash
# ============================================================
# ProVision OS — Unified Linux/macOS Launcher
# ============================================================
set -euo pipefail

# Resolve ROOT_DIR to current directory
ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
PYVENV="$ROOT_DIR/.venv"
DATA_DIR="$ROOT_DIR/data"
MODELS_DIR="$DATA_DIR/models"
VENV_PY="$PYVENV/bin/python"

# ── Branding ───────────────────────────────────────────────────────────
echo ""
echo "  ██████╗ ██████╗  ██████╗ ██╗   ██╗██╗███████╗██╗ ██████╗ ███╗  "
echo "  ██╔══██╗██╔══██╗██╔═══██╗██║   ██║██║██╔════╝██║██╔═══██╗████╗ "
echo "  ██████╔╝██████╔╝██║   ██║██║   ██║██║███████╗██║██║   ██║██╔██╗"
echo "  ██╔═══╝ ██╔══██╗██║   ██║╚██╗ ██╔╝██║╚════██║██║██║   ██║██║╚██"
echo "  ██║     ██║  ██║╚██████╔╝ ╚████╔╝ ██║███████║██║╚██████╔╝██║ ╚█"
echo "  ╚═╝     ╚═╝  ╚═╝ ╚═════╝   ╚═══╝  ╚═╝╚══════╝╚═╝ ╚═════╝╚═╝  ╚"
echo ""
echo "  Clinical AI Monitoring Platform  |  v2.0"
echo ""

# ── 1. Virtualenv ──────────────────────────────────────────────────────
if [ ! -d "$PYVENV" ]; then
  echo "[+] Creating Python virtualenv at .venv ..."
  python3 -m venv "$PYVENV"
fi

# ── 2. Requirements ────────────────────────────────────────────────────
echo "[+] Checking Python requirements ..."
"$VENV_PY" -m pip install --upgrade pip setuptools wheel -q 2>/dev/null || true

if ! "$VENV_PY" -c "import torch" 2>/dev/null; then
  echo "[+] Installing PyTorch (CPU-only) ..."
  "$VENV_PY" -m pip install torch --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
fi

if ! "$VENV_PY" -c "import torchvision" 2>/dev/null; then
  echo "[+] Installing torchvision (CPU-only) ..."
  "$VENV_PY" -m pip install torchvision --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
fi

"$VENV_PY" -m pip install -r "$ROOT_DIR/requirements.txt" -q 2>/dev/null || \
  "$VENV_PY" -m pip install -r "$ROOT_DIR/requirements.txt"
echo "[✓] Dependencies ready."

# ── 3. Data directories ────────────────────────────────────────────────
mkdir -p "$MODELS_DIR" "$DATA_DIR/reports" "$DATA_DIR/alerts/videos"

# ── 4. AI model weights ────────────────────────────────────────────────
YOLO_TARGET="$MODELS_DIR/yolov8n.pt"
if [ ! -f "$YOLO_TARGET" ]; then
  LEGACY_YOLO="/home/ej/PROVISION_OS/models/yolov8n.pt"
  if [ -f "$LEGACY_YOLO" ]; then
    echo "[+] Restoring YOLOv8 weights from legacy cache ..."
    cp "$LEGACY_YOLO" "$YOLO_TARGET"
    echo "[✓] Weights restored."
  else
    echo "[*] YOLOv8 weights not found — they will auto-download on first use."
  fi
else
  echo "[✓] AI model weights present."
fi

# ── 5. Qt display detection ────────────────────────────────────────────
py_ver=$("$VENV_PY" -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
export QT_QPA_PLATFORM_PLUGIN_PATH="$PYVENV/lib/python$py_ver/site-packages/PyQt6/Qt6/plugins"
export QT_LOGGING_RULES="*.debug=false;qt.qpa.xcb*=false"

if [ -n "${DISPLAY:-}" ]; then
  # Test xcb in a subprocess
  XCB_OK=0
  QT_QPA_PLATFORM=xcb "$VENV_PY" -c "
import sys
from PyQt6.QtWidgets import QApplication, QLabel
app = QApplication([])
w = QLabel('test')
w.show()
app.processEvents()
sys.exit(0)
" >/dev/null 2>&1 && XCB_OK=1 || XCB_OK=0

  if [ "$XCB_OK" -eq 1 ]; then
    echo "[✓] Qt xcb display initialized."
    export QT_QPA_PLATFORM=xcb
  else
    echo ""
    echo "[!] Qt xcb platform plugin could not start (missing libxcb-cursor0)."
    echo "    Fix:  sudo apt install -y libxcb-cursor0 libxcb-cursor-dev"
    echo "    Falling back to offscreen mode."
    echo ""
    export QT_QPA_PLATFORM=offscreen
  fi
else
  echo "[*] No DISPLAY — running in headless/offscreen mode."
  export QT_QPA_PLATFORM=offscreen
fi

# ── 6. Launch ──────────────────────────────────────────────────────────
exec "$VENV_PY" "$ROOT_DIR/launcher/run_app.py"
