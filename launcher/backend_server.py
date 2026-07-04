#!/usr/bin/env python3
"""
ProVision OS — Backend Server Launcher
======================================
1. Initialize managers and check data directories.
2. Start Flask server on port 5000 in a daemon thread.
3. Keep running and wait for termination signal.
4. Clean shutdown on SIGINT/SIGTERM.
"""
import os
import sys
import time
import signal

# Ensure workspace root is in sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT_DIR = os.path.dirname(SCRIPT_DIR)
sys.path.insert(0, ROOT_DIR)

from backend.config.settings_manager import SettingsManager
from backend.config.state_manager import StateManager
from backend.web.app import WebServer
from backend.utils.helpers import get_data_dir, log_message

def main():
    log_message("BackendLauncher", "Initializing ProVision OS Backend Server…")
    
    data_dir = get_data_dir()

    # Initialize core managers
    settings_mgr = SettingsManager(data_dir)
    state_mgr    = StateManager(data_dir)

    # Start Flask web companion on port 5000
    web_server = WebServer(host="0.0.0.0", port=5000, state_mgr=state_mgr)
    web_server.start()

    # Allow Flask web server time to bind/start listening
    time.sleep(0.5)
    log_message("BackendLauncher", "Backend services online. Press Ctrl+C to terminate.")

    # Graceful shutdown handler
    running = True
    def shutdown_handler(signum, frame):
        nonlocal running
        log_message("BackendLauncher", f"Received signal {signum}. Initiating shutdown...")
        running = False

    signal.signal(signal.SIGINT, shutdown_handler)
    signal.signal(signal.SIGTERM, shutdown_handler)

    try:
        while running:
            time.sleep(1)
    except KeyboardInterrupt:
        log_message("BackendLauncher", "Interrupted. Stopping web server…")
    finally:
        web_server.shutdown()
        log_message("BackendLauncher", "Backend stopped cleanly.")

if __name__ == "__main__":
    main()
