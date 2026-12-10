#!/usr/bin/env python3
"""Choose an available iPhone simulator without relying on a specific model name."""
import json
import subprocess

try:
    inventory = json.loads(subprocess.check_output(
        ["xcrun", "simctl", "list", "devices", "available", "--json"], timeout=60
    ))
except subprocess.TimeoutExpired:
    raise SystemExit("Simulator discovery timed out after 60 seconds. Check the CoreSimulator service and installed runtimes.")
candidates = []
for runtime, devices in inventory["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(int(part) for part in runtime.split(".iOS-")[1].split("-"))
    if version < (17, 6):
        continue
    for device in devices:
        if device.get("isAvailable") and device["name"].startswith("iPhone"):
            candidates.append((device.get("state") == "Booted", version, device["udid"]))
if not candidates:
    raise SystemExit("No available iPhone simulator with iOS 17.6 or later. Install an iOS runtime in Xcode.")
print(max(candidates)[2])
