import os
import sys
import time
import subprocess
import urllib.request
import urllib.error
import platform

# Ensure workspace root is in sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT_DIR = os.path.dirname(SCRIPT_DIR)
sys.path.insert(0, ROOT_DIR)

def is_display_available():
    # If explicitly running headless/offscreen
    if os.environ.get("QT_QPA_PLATFORM") == "offscreen":
        return False
    # Windows always runs with graphical session unless headless server
    if platform.system() == "Windows":
        return True
    # On Linux/macOS, check for DISPLAY environment variable
    return bool(os.environ.get("DISPLAY"))

def main():
    print("[+] Starting ProVision OS...")
    
    python_exe = sys.executable
    backend_script = os.path.join(SCRIPT_DIR, "backend_server.py")
    gui_script = os.path.join(SCRIPT_DIR, "gui_client.py")

    # Set up runtime environment
    env = os.environ.copy()
    env["PYTHONPATH"] = ROOT_DIR

    # Check GUI display availability
    gui_available = is_display_available()

    if not gui_available:
        print("[*] No display server detected (headless mode). Starting backend only in foreground.")
        try:
            subprocess.run([python_exe, backend_script], env=env, check=True)
        except KeyboardInterrupt:
            print("\n[+] Interrupted. Exiting.")
        return

    # Start backend in background
    print("[+] Launching backend server...")
    backend_proc = subprocess.Popen(
        [python_exe, backend_script],
        env=env
    )

    # Wait for backend to be healthy (max 10 seconds)
    print("[+] Waiting for backend server to start...")
    retries = 20
    healthy = False
    while retries > 0:
        if backend_proc.poll() is not None:
            print("[!] Backend server stopped unexpectedly.")
            sys.exit(1)
        try:
            with urllib.request.urlopen("http://localhost:5000/health", timeout=0.5) as response:
                if response.status == 200:
                    healthy = True
                    break
        except Exception:
            pass
        time.sleep(0.5)
        retries -= 1

    if not healthy:
        print("[!] Backend failed to start or respond to health checks in time.")
        backend_proc.terminate()
        sys.exit(1)

    print("[✓] Backend is ready. Launching frontend GUI client...")
    try:
        # Run frontend synchronously
        subprocess.run([python_exe, gui_script], env=env, check=True)
    except KeyboardInterrupt:
        print("\n[+] Interrupted by user.")
    except Exception as e:
        print(f"[!] Frontend error or terminated: {e}")
    finally:
        print("[+] Stopping backend server...")
        backend_proc.terminate()
        try:
            backend_proc.wait(timeout=3)
        except subprocess.TimeoutExpired:
            backend_proc.kill()
        print("[✓] Shutdown complete.")

if __name__ == "__main__":
    main()
