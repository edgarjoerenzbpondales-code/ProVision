# PROVISION OS 👁️ — AI-Powered Clinical Patient Monitoring System

[![System Version](https://img.shields.io/badge/version-2.0.0-blue.svg)](scripts/run_app.py)
[![Flask WebApp](https://img.shields.io/badge/Companion-Flask-lightgrey.svg)](backend/web/app.py)
[![PyQt6 Desktop](https://img.shields.io/badge/GUI-PyQt6-green.svg)](scripts/gui_client.py)
[![YOLOv8 Inference](https://img.shields.io/badge/Inference-YOLOv8-orange.svg)](backend/tracking/yolo_detector.py)
[![Platform Linux/Windows](https://img.shields.io/badge/Platform-Linux%20%7C%20Windows-blue.svg)](README.md)

> [!WARNING]
> **Data Simulation Disclaimer:** This repository is configured for demonstration purposes. All data, telemetry, and metrics displayed in the frontend are simulated for display only and are not intended for significant or production use. The backend processing and actual data pipelines have been decoupled for this public release.

**ProVision OS** is a production-grade, AI-powered patient monitoring system built for clinical environments. It continuously streams live video from remote ESP32-CAM nodes over a local wireless network, runs real-time computer vision inference (YOLOv8 & MediaPipe) for fall detection, seizure monitoring, and gesture recognition, and surfaces actionable telemetry to clinical staff through a premium dark-mode PyQt6 desktop interface and interactive Flask web dashboard.

---

## 📌 Architecture Overview

```mermaid
graph TD
    %% Camera Nodes
    subgraph Hardware [ESP32-CAM Node]
        Firmware[ESPPROVISION.ino]
        Cam[MJPEG Camera Stream]
        Comms[HTTP Client Handshake]
    end

    %% PyQt6 Desktop Client
    subgraph Desktop [PyQt6 Desktop Application]
        GUI[PyQt6 Main Window]
        WebFrame[QWebEngineView Frame]
        QThread[QThread Camera Worker]
        
        %% CV Engines
        subgraph CV [AI Inference Engine]
            YOLO[YOLOv8 Person Detection]
            MP[MediaPipe Pose & Hand Estimation]
            Seizure[Seizure Oscillation Detector]
            Fall[Fall Angle Detector]
            Gesture[15-Chord Gesture System]
        end
        
        %% Alert System
        Alerts[Alert Manager]
        Slicer[Video Slicer Daemon]
        
        QThread -->|Frame Stream| YOLO
        YOLO --> MP
        MP --> Seizure
        MP --> Fall
        MP --> Gesture
        CV -->|Alert Event| Alerts
        Alerts -->|Trigger Clip| Slicer
        GUI --> WebFrame
    end

    %% Web Server
    subgraph WebServer [Flask Web Companion]
        Flask[Flask App Server]
        Discovery[Handshake Endpoint]
        REST[REST & Stream APIs]
        Auth[Clinician Authentication]
        Reports[DOCX Report Builder]
        
        Flask --> Discovery
        Flask --> REST
        Flask --> Auth
        Flask --> Reports
    end

    %% Storage
    subgraph Storage [Local Data Directory]
        JSON[JSON Stores:<br>• settings.json<br>• cameras.json<br>• profiles.json<br>• alerts_log.json]
        Vids[Alert Video Clips]
        Docx[Reports folder]
    end

    %% Connections
    Comms -->|HTTP Handshake| Discovery
    Cam -->|MJPEG Stream| QThread
    WebFrame <-->|HTTP / HTML5| REST
    Flask <-->|File Reads/Writes| Storage
    Alerts -->|Log Alerts| Storage
```

---

## ✨ Key Features

1. **AI Inference & Computer Vision Core**:
   - **YOLOv8 Person Tracking**: Real-time multi-person bounding box projection with click-to-lock patient tracking.
   - **MediaPipe Pose & Hand Estimation**: Full-body skeletal overlays, fall angle calculation, and 21-point hand landmark extraction.
   - **Seizure Detection**: Dynamic oscillation frequency analysis and shake-amplitude thresholding.
   - **15-Chord Hand Gestures**: Maps thumb-to-finger chord combinations (bitmask 1–15) to custom clinical requests.

2. **Decoupled Stream Processing**:
   - Multi-camera MJPEG stream ingestion via decoupled `QThread` workers with bounding frame buffers to prevent memory leaks.
   - Live stream rendering in PyQt6 frontend alongside continuous AI pipeline processing at ~30 FPS.

3. **Event Recording & Incident Center**:
   - **4-Second Video Slicing**: Automatically compiles ±2 seconds of raw frames around each alert event into an MP4 clip.
   - **Incident Log & Playback**: View, filter, and review alert events frame-by-frame directly from the GUI.

4. **Clinical Documentation & Analytics**:
   - **Clinical Reports (DOCX)**: Compiles patient demographics, caregiver assignments, and historical alert logs into formatted DOCX files.
   - **Visual Analytics**: Interactive 24-hour logs, category pie charts, and monthly trend graphs.

---

## 📂 Repository Structure

The ProVision OS repository is structured as a unified, cross-platform project supporting both Windows and Linux hosts:

```text
ProVisionOS/
├── assets/                  # UI images, stylesheets and graphic assets
├── backend/                 # Core server, workers and AI tracking engines
│   ├── alerts/              # Alert registration and video slicer compiler
│   ├── analytics/           # Matplotlib chart helpers
│   ├── cameras/             # HTTP discovery handshake handler
│   ├── config/              # Thread-safe state & settings managers
│   ├── reports/             # Patient DOCX report builder
│   ├── services/            # QThread camera worker stream processor
│   ├── tracking/            # YOLOv8, MediaPipe, seizure & gesture detectors
│   ├── utils/               # File log writer, path resolvers & helpers
│   └── web/                 # Flask web companion server & auth controllers
├── data/                    # Runtime local database (settings, logs, profiles)
├── deployment/              # Deployment configurations and service units
├── firmware/                # ESP32-CAM Arduino sketch (ESPPROVISION.ino)
├── frontend/                # Flask template pages (Jinja2) & static web files
│   ├── static/              # Compiled CSS/JS assets
│   └── templates/           # HTML dashboard pages
├── scripts/                 # Launcher utility scripts
│   ├── backend_server.py    # Background Flask server boot wrapper
│   ├── gui_client.py        # Qt browser interface runner
│   └── run_app.py           # Cross-platform orchestration script
├── tests/                   # Test suite files
│   └── test_pipeline.py     # End-to-end processing pipeline validation
├── requirements.txt         # Unified Python dependencies list
├── run.sh                   # Unix launcher shell script
├── run.bat                  # Windows batch command launcher
├── run.ps1                  # Windows PowerShell launcher script
└── README.md                # Main documentation markdown (this file)
```

---

## ⚙️ Setup & Installation

### 💻 1. Unified Web Dashboard & GUI Client

The system requires **Python 3.10+** and runs natively on Windows and Linux hosts.

#### Step 1: Open the Repository Directory
Clone or navigate to the repository root directory.

#### Step 2: Running the System
Use the self-contained launcher script corresponding to your operating system to automatically set up the virtual environment (`.venv`), install requirements, restore AI models, and run both backend/frontend layers.

**On Linux (Bash):**
```bash
chmod +x run.sh
./run.sh
```
*(Note: requires `libxcb-cursor0` on Debian/Ubuntu-based distributions for PyQt6: `sudo apt install libxcb-cursor0`)*

**On Windows (Command Prompt):**
```cmd
run.bat
```

**On Windows (PowerShell):**
```powershell
.\run.ps1
```

Once running, the web dashboard companion is also accessible externally at:
```
http://localhost:5000
```
Default Login Credentials: `admin` / `admin123`.

---

### 🔌 2. ESP32-CAM Embedded Firmware

Flash the firmware located at `firmware/ESPPROVISION.ino` using the Arduino IDE.

#### Required Libraries
Ensure the following libraries are installed in your Arduino environment:
- `WiFi.h` (Built-in ESP32)
- `WebServer.h` (Built-in ESP32)

#### ESP32-CAM Hardware Configuration
The firmware targets standard **ESP32-CAM (AI-Thinker)** modules. Pin assignments are preconfigured in the sketch.

#### Configuration Update
Before compiling/uploading, update the WiFi SSID, password, and hospital network target IP in `firmware/ESPPROVISION.ino`:
```cpp
const char* ssid = "YourWiFiSSID";
const char* password = "YourWiFiPassword";
const char* host_ip = "192.168.1.XX"; // IP address of your ProVision OS host
```

Once flashed, the ESP32-CAM node automatically executes a handshake with the dashboard on boot. You can approve or reject the node via the **Infrastructure & Settings** queue in the dashboard.

---

## 🧪 Verification & Testing

To verify the core AI inference pipeline, YOLOv8 tracking capability, MediaPipe pose parsing, and incident video slicing modules offline, execute the automated verification test from the repository root:

**On Linux/macOS:**
```bash
.venv/bin/python tests/test_pipeline.py
```

**On Windows:**
```cmd
.venv\Scripts\python tests\test_pipeline.py
```

Expected output confirms the detection loops are healthy and the CV systems are functional.
