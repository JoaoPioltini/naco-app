#!/bin/bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"
verification_dir="${NACO_VERIFICATION_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/naco-verify.XXXXXX")}"
mkdir -p "$verification_dir"

python3 scripts/validate_resources.py
swift test --scratch-path "$verification_dir/core"
simulator_udid="${NACO_SIMULATOR_UDID:-$(python3 scripts/select_simulator.py)}"
xcodebuild \
  -project chefe/chefe.xcodeproj \
  -scheme chefe \
  -sdk iphonesimulator \
  -destination "platform=iOS Simulator,id=$simulator_udid" \
  -parallel-testing-enabled NO \
  -derivedDataPath "$verification_dir/DerivedData" \
  -resultBundlePath "$verification_dir/UI.xcresult" \
  CODE_SIGNING_ALLOWED=NO test
