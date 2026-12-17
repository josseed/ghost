#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if xcrun swift -e 'import XCTest' >/dev/null 2>&1; then
  exec swift test
fi
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
swiftc -parse-as-library Sources/GhostSecurity/*.swift Tests/GhostSecurityTests/*.swift -o "$work/security"
"$work/security"
