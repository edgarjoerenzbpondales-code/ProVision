# Get the absolute directory path where this script is located
$SystemDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $SystemDir

$VenvDir = Join-Path $SystemDir "venv"
$VenvPython = Join-Path $VenvDir "Scripts\python.exe"

Write-Host "============================================="
Write-Host " Starting ProVision OS Clinical Platform"
Write-Host "============================================="
Write-Host "System directory: $SystemDir"
Write-Host "Python virtual env: $VenvPython"
Write-Host "============================================="

# 1. Create virtualenv if not exists
if (-not (Test-Path $VenvPython)) {
    Write-Host "[+] Creating Python virtualenv at .venv ..."
    python -m venv $VenvDir
    if (-not (Test-Path $VenvPython)) {
        Write-Error "Error: Failed to create virtual environment. Please ensure Python is installed and added to PATH."
        Exit 1
    }
}

# 2. Check/Install requirements
Write-Host "[+] Checking Python requirements ..."
& $VenvPython -m pip install --upgrade pip setuptools wheel -q
# Install torch and torchvision if not present
& $VenvPython -c "import torch" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[+] Installing PyTorch (CPU-only) ..."
    & $VenvPython -m pip install torch --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
}

& $VenvPython -c "import torchvision" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[+] Installing torchvision (CPU-only) ..."
    & $VenvPython -m pip install torchvision --index-url https://download.pytorch.org/whl/cpu --no-cache-dir -q
}

& $VenvPython -m pip install -r (Join-Path $SystemDir "requirements.txt") -q
Write-Host "[✓] Dependencies ready."

# 3. Create required directories
$DataDir = Join-Path $SystemDir "data"
$ModelsDir = Join-Path $DataDir "models"
$ReportsDir = Join-Path $DataDir "reports"
$VideosDir = Join-Path $DataDir "alerts\videos"

if (-not (Test-Path $ModelsDir)) { New-Item -ItemType Directory -Path $ModelsDir -Force | Out-Null }
if (-not (Test-Path $ReportsDir)) { New-Item -ItemType Directory -Path $ReportsDir -Force | Out-Null }
if (-not (Test-Path $VideosDir)) { New-Item -ItemType Directory -Path $VideosDir -Force | Out-Null }

# 4. Check/Copy YOLO weights
$YoloTarget = Join-Path $ModelsDir "yolov8n.pt"
$LegacyYolo = "C:\PROVISION_OS\models\yolov8n.pt"

if (-not (Test-Path $YoloTarget)) {
    if (Test-Path $LegacyYolo) {
        Write-Host "[+] Restoring YOLOv8 weights from legacy cache ..."
        Copy-Item -Path $LegacyYolo -Destination $YoloTarget -Force
        Write-Host "[✓] Weights restored."
    } else {
        Write-Host "[*] YOLOv8 weights not found — they will auto-download on first use."
    }
} else {
    Write-Host "[✓] AI model weights present."
}

# 5. Execute the app
& $VenvPython launcher/run_app.py $args
