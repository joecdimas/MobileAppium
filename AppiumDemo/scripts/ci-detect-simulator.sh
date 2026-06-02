#!/usr/bin/env bash
# Detects an available iPhone simulator and exports vars for Appium + xcodebuild.
set -euo pipefail

PREFERRED_DEVICES=("iPhone 17" "iPhone 16" "iPhone 16 Pro" "iPhone 15")
RUNTIME_VERSION=""

if command -v python3 >/dev/null 2>&1; then
  RUNTIME_VERSION=$(python3 <<'PY'
import json, subprocess, re
out = subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "available", "-j"], text=True)
data = json.loads(out)
versions = []
for rt in data.get("runtimes", []):
    if not rt.get("isAvailable"):
        continue
    name = rt.get("name", "")
    if "iOS" in name:
        m = re.search(r"iOS (\d+\.\d+)", name)
        if m:
            versions.append(m.group(1))
if versions:
    versions.sort(key=lambda v: tuple(int(x) for x in v.split(".")), reverse=True)
    print(versions[0])
PY
)
fi

DEVICE_NAME=""
for candidate in "${PREFERRED_DEVICES[@]}"; do
  if xcrun simctl list devices available | grep -F "${candidate} (" >/dev/null 2>&1; then
    DEVICE_NAME="${candidate}"
    break
  fi
done

if [[ -z "${DEVICE_NAME}" ]]; then
  echo "No supported iPhone simulator found on this runner."
  xcrun simctl list devices available
  exit 1
fi

if [[ -z "${RUNTIME_VERSION}" ]]; then
  RUNTIME_VERSION="26.4"
fi

echo "Using simulator: ${DEVICE_NAME} (iOS ${RUNTIME_VERSION})"
BASH_ENV="${BASH_ENV:-/tmp/circleci-bash-env}"
mkdir -p "$(dirname "${BASH_ENV}")"
touch "${BASH_ENV}"
echo "export IOS_DEVICE_NAME=${DEVICE_NAME}" >> "${BASH_ENV}"
echo "export IOS_PLATFORM_VERSION=${RUNTIME_VERSION}" >> "${BASH_ENV}"
