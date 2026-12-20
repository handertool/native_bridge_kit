#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
selector="$script_dir/select-publish-packages.sh"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT
output_file="$temp_dir/github-output"

assert_selection() {
  local ref_name="$1"
  local expected="$2"
  local actual

  : > "$output_file"
  GITHUB_REF_NAME="$ref_name" GITHUB_OUTPUT="$output_file" bash "$selector"
  actual="$(sed -n 's/^packages=//p' "$output_file")"
  if [[ "$actual" != "$expected" ]]; then
    echo "Expected '$ref_name' to select '$expected', got '$actual'." >&2
    exit 1
  fi
}

assert_rejected() {
  local ref_name="$1"

  : > "$output_file"
  if GITHUB_REF_NAME="$ref_name" GITHUB_OUTPUT="$output_file" bash "$selector" >/dev/null 2>&1; then
    echo "Expected selector to reject '$ref_name'." >&2
    exit 1
  fi
}

assert_selection 'v0.1.7' 'all'
assert_selection 'v0.1.7-rc.1' 'all'
assert_selection \
  'v0.1.6-recover-native_bridge_kit+native_bridge_kit_ios_gen+native_bridge_kit_gen+native_bridge_kit_cli' \
  'native_bridge_kit,native_bridge_kit_ios_gen,native_bridge_kit_gen,native_bridge_kit_cli'
assert_selection 'v0.1.6-recover-native_bridge_kit' 'native_bridge_kit'

assert_rejected 'v0.1.6-recover-'
assert_rejected 'v0.1.6-recover-native_bridge_kit+'
assert_rejected 'v0.1.6-recover-native_bridge_kit++native_bridge_kit_cli'
assert_rejected 'v0.1.6-recover-unknown_package'
assert_rejected 'v0.1.6-recovery-native_bridge_kit'

echo 'All package selector tests passed.'
