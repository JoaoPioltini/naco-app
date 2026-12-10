#!/bin/bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"
verification_dir="${NACO_VERIFICATION_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/naco-verify.XXXXXX")}"
mkdir -p "$verification_dir"

mode="${1:-all}"
case "$mode" in all|core|ui) ;; *) printf 'Usage: %s [all|core|ui]\n' "$0" >&2; exit 2 ;; esac

if [[ "$mode" != ui ]]; then
  printf 'Validating bundled resources\n'
  python3 scripts/validate_resources.py
  printf 'Running core tests\n'
  swift test --scratch-path "$verification_dir/core"
fi
if [[ "$mode" == core ]]; then exit 0; fi
printf 'Selecting an iPhone simulator\n'
simulator_udid="${NACO_SIMULATOR_UDID:-$(python3 scripts/select_simulator.py)}"
printf 'Preparing the selected simulator\n'
python3 scripts/boot_simulator.py "$simulator_udid"
printf 'Building and testing iOS flows\n'
xcodebuild \
  -project chefe/chefe.xcodeproj \
  -scheme chefe \
  -sdk iphonesimulator \
  -destination "platform=iOS Simulator,id=$simulator_udid" \
  -destination-timeout 90 \
  -test-timeouts-enabled YES \
  -default-test-execution-time-allowance 180 \
  -maximum-test-execution-time-allowance 300 \
  -parallel-testing-enabled NO \
  -derivedDataPath "$verification_dir/DerivedData" \
  -resultBundlePath "$verification_dir/UI.xcresult" \
  CODE_SIGNING_ALLOWED=NO test
