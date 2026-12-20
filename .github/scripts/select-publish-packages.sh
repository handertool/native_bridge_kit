#!/usr/bin/env bash
set -euo pipefail

ref_name="${GITHUB_REF_NAME:-}"
output_file="${GITHUB_OUTPUT:-}"

if [[ -z "$ref_name" || -z "$output_file" ]]; then
  echo "GITHUB_REF_NAME and GITHUB_OUTPUT must be set." >&2
  exit 1
fi

if [[ "$ref_name" == *-recover* ]]; then
  if [[ "$ref_name" =~ ^v[0-9]+\.[0-9]+\.[0-9]+-recover-([a-z0-9_]+(\+[a-z0-9_]+)*)$ ]]; then
    package_names="${BASH_REMATCH[1]//+/,}"
  else
    echo "Malformed recovery tag: $ref_name" >&2
    exit 1
  fi

  IFS=',' read -r -a packages <<< "$package_names"
  for package in "${packages[@]}"; do
    case "$package" in
      native_bridge_kit_annotation|native_bridge_kit|native_bridge_kit_dart_gen|native_bridge_kit_android_gen|native_bridge_kit_ios_gen|native_bridge_kit_gen|native_bridge_kit_cli)
        ;;
      *)
        echo "Unknown package in recovery tag: $package" >&2
        exit 1
        ;;
    esac
  done
else
  if [[ ! "$ref_name" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([+-][A-Za-z0-9.-]+)?$ ]]; then
    echo "Not a supported release tag: $ref_name" >&2
    exit 1
  fi
  package_names=all
fi

printf 'packages=%s\n' "$package_names" >> "$output_file"
