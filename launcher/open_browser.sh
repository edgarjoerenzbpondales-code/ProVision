#!/usr/bin/env bash
echo "[+] Opening ProVision OS Dashboard in Browser (App Mode / Fullscreen)..."
if command -v microsoft-edge &> /dev/null; then
    microsoft-edge --app=http://localhost:5000 --start-fullscreen &
elif command -v google-chrome &> /dev/null; then
    google-chrome --app=http://localhost:5000 --start-fullscreen &
elif command -v chromium-browser &> /dev/null; then
    chromium-browser --app=http://localhost:5000 --start-fullscreen &
else
    # Fallback to default browser
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open "http://localhost:5000"
    else
        xdg-open "http://localhost:5000"
    fi
fi
