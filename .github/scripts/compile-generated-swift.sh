#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

swiftc \
  -emit-module \
  -module-name Flutter \
  -emit-module-path "$temp_dir/Flutter.swiftmodule" \
  "$repo_root/.github/fixtures/ios/Flutter.swift"

for generated_file in \
  lib/native/device_info_bridge.g.swift \
  examples/device-info-app/lib/native/device_info_bridge.g.swift; do
  swiftc -typecheck -I "$temp_dir" "$repo_root/$generated_file"
done
