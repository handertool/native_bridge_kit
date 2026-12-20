#!/usr/bin/env bash
set -euo pipefail

ref_name="${GITHUB_REF_NAME:-}"
output_file="${GITHUB_OUTPUT:-}"

if [[ -z "$ref_name" || -z "$output_file" ]]; then
  echo "GITHUB_REF_NAME and GITHUB_OUTPUT must be set." >&2
  exit 1
fi

if [[ "$ref_name" == "v0.1.6" ]]; then
  package_names=native_bridge_kit,native_bridge_kit_ios_gen,native_bridge_kit_gen,native_bridge_kit_cli
elif [[ "$ref_name" == *-recover* ]]; then
  echo "Recovery must use the exact v0.1.6 tag: $ref_name" >&2
  exit 1
elif [[ "$ref_name" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*)?(\+[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*)?$ ]]; then
  package_names=all
else
  echo "Not a supported release tag: $ref_name" >&2
  exit 1
fi

if [[ "$package_names" != "all" ]]; then
  IFS=',' read -r -a packages <<< "$package_names"
  for package in "${packages[@]}"; do
    case "$package" in
      native_bridge_kit_annotation|native_bridge_kit|native_bridge_kit_dart_gen|native_bridge_kit_android_gen|native_bridge_kit_ios_gen|native_bridge_kit_gen|native_bridge_kit_cli)
        ;;
      *)
        echo "Unknown package in selection: $package" >&2
        exit 1
        ;;
    esac
  done
fi

printf 'packages=%s\n' "$package_names" >> "$output_file"
