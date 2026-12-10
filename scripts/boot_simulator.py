#!/usr/bin/env python3
"""Boot the selected simulator with bounded waits before XCTest starts."""
import subprocess
import sys

identifier = sys.argv[1]
try:
    boot = subprocess.run(["xcrun", "simctl", "boot", identifier], capture_output=True, text=True, timeout=30)
    if boot.returncode and "Booted" not in boot.stderr:
        raise SystemExit(boot.stderr.strip())
    subprocess.run(["xcrun", "simctl", "bootstatus", identifier, "-b"], check=True, timeout=180)
except subprocess.TimeoutExpired:
    raise SystemExit("Simulator boot timed out. Check CoreSimulator and the installed runtime.")
