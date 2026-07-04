@echo off
REM ============================================================
REM ProVision OS — Windows Self-Contained Launcher
REM ============================================================

echo.
echo   Clinical AI Monitoring Platform ^| Windows Launcher
echo.

REM 1. Find Python executable
set "PYTHON_CMD="
for %%p in (
    "C:\Program Files\KiCad\10.0\bin\python.exe"
    "C:\Program Files\Python312\python.exe"
    "C:\Program Files\Python311\python.exe"
    "C:\Program Files\Python310\python.exe"
    "%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe"
    "%USERPROFILE%\AppData\Local\Programs\Python\Python311\python.exe"
    "%USERPROFILE%\AppData\Local\Programs\Python\Python310\python.exe"
) do (
    if exist %%p (
        set "PYTHON_CMD=%%~p"
        goto :found_python
    )
)

REM Fallback to py or python if version check passes
py -0 >nul 2>nul
if not errorlevel 1 (
    set "PYTHON_CMD=py"
    goto :found_python
)

python --version >nul 2>nul
if not errorlevel 1 (
    set "PYTHON_CMD=python"
    goto :found_python
)

:found_python
if "%PYTHON_CMD%"=="" (
    echo [!] Python was not found on your system or in common directories.
    echo     Please install Python 3.10+ or add it to your system PATH.
    exit /b 1
)

REM 2. Create virtualenv if not exists
if not exist venv (
    echo [+] Creating Python virtualenv at venv using %PYTHON_CMD% ...
    "%PYTHON_CMD%" -m venv venv
    if errorlevel 1 (
        echo [!] Failed to create virtualenv.
        exit /b 1
    )
)

REM 2. Install requirements
echo [+] Checking Python requirements ...
venv\Scripts\python -m pip install --upgrade pip setuptools wheel -q 2>nul
if errorlevel 1 (
     venv\Scripts\python -m pip install --upgrade pip setuptools wheel
)

REM Install torch and torchvision (CPU-only) if not present
venv\Scripts\python -c "import torch" 2>nul
if errorlevel 1 (
    echo [+] Installing PyTorch CPU-only ...
    venv\Scripts\python -m pip install torch --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
)

venv\Scripts\python -c "import torchvision" 2>nul
if errorlevel 1 (
    echo [+] Installing torchvision CPU-only ...
    venv\Scripts\python -m pip install torchvision --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
)

venv\Scripts\python -m pip install -r requirements.txt -q 2>nul
if errorlevel 1 (
    venv\Scripts\python -m pip install -r requirements.txt
)
echo [✓] Dependencies ready.

REM 3. Create required directories
if not exist data\models mkdir data\models
if not exist data\reports mkdir data\reports
if not exist data\alerts\videos mkdir data\alerts\videos

REM 4. Check/Copy YOLO weights
if not exist data\models\yolov8n.pt (
    if exist C:\PROVISION_OS\models\yolov8n.pt (
        echo [+] Restoring YOLOv8 weights from legacy cache ...
        copy C:\PROVISION_OS\models\yolov8n.pt data\models\yolov8n.pt >nul
        echo [✓] Weights restored.
    ) else (
        echo [*] YOLOv8 weights not found — they will auto-download on first use.
    )
) else (
    echo [✓] AI model weights present.
)

REM 5. Run launcher
venv\Scripts\python launcher\run_app.py
