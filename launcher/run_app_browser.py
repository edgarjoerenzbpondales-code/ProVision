import os
import sys
import time
import subprocess
import urllib.request
import urllib.error

# Ensure workspace root is in sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT_DIR = os.path.dirname(SCRIPT_DIR)
sys.path.insert(0, ROOT_DIR)

def main():
    print("[+] Starting ProVision OS Backend...")
    python_exe = sys.executable
    backend_script = os.path.join(SCRIPT_DIR, "backend_server.py")

    env = os.environ.copy()
    env["PYTHONPATH"] = ROOT_DIR

    # Launch backend in the background
    backend_proc = subprocess.Popen([python_exe, backend_script], env=env)

    # Wait for backend to be healthy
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
        print("[!] Backend failed to start in time.")
        backend_proc.terminate()
        sys.exit(1)

    print("[✓] Backend is ready. Launching Microsoft Edge in fullscreen app mode...")
    try:
        # Run Edge synchronously (waits for window to close)
        subprocess.run(["msedge.exe", "--app=http://localhost:5000/", "--start-fullscreen"], check=True)
    except KeyboardInterrupt:
        print("\n[+] Interrupted by user.")
    except Exception as e:
        print(f"[!] Browser process error: {e}")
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
