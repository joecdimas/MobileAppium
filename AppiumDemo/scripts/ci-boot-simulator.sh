#!/usr/bin/env bash
set -euo pipefail

DEVICE_NAME="${IOS_DEVICE_NAME:-iPhone 17}"

UDID=$(python3 <<PY
import json, subprocess, os
device_name = os.environ.get("IOS_DEVICE_NAME", "iPhone 17")
out = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"], text=True)
data = json.loads(out)
for runtime, devices in data.get("devices", {}).items():
    if "iOS" not in runtime:
        continue
    for dev in devices:
        if dev.get("name") == device_name and dev.get("isAvailable"):
            print(dev["udid"])
            raise SystemExit(0)
raise SystemExit("Device not found: " + device_name)
PY
)

echo "Booting ${DEVICE_NAME} (${UDID})"
xcrun simctl boot "${UDID}" 2>/dev/null || true
xcrun simctl bootstatus "${UDID}" -b
