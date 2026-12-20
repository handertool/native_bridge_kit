#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

snapshot_generated_outputs() {
  local destination="$1"
  mkdir -p "$destination"

  for generated_dir in \
    lib/native \
    examples/device-info-app/lib/native; do
    if [[ -d "$generated_dir" ]]; then
      while IFS= read -r -d '' generated_file; do
        mkdir -p "$destination/$(dirname "$generated_file")"
        cp "$generated_file" "$destination/$generated_file"
      done < <(
        find "$generated_dir" -maxdepth 1 -type f \
          \( -name '*.g.dart' -o -name '*.g.kt' -o -name '*.g.swift' \) \
          -print0
      )
    fi
  done
}

flutter pub get
snapshot_generated_outputs "$temp_dir/before"
dart run build_runner build --delete-conflicting-outputs

(
  cd examples/device-info-app
  flutter pub get
  dart run build_runner build --delete-conflicting-outputs
)

snapshot_generated_outputs "$temp_dir/after"
if ! diff -ru "$temp_dir/before" "$temp_dir/after"; then
  echo "::error::Generated bridge output is stale. Regenerate and commit the updated files."
  exit 1
fi

flutter analyze --no-fatal-infos
flutter test

(
  cd packages/native_bridge_kit
  flutter pub get
  flutter analyze --no-fatal-infos
  flutter test
)

for package in \
  packages/native_bridge_kit_annotation \
  packages/native_bridge_kit_cli \
  packages/native_bridge_kit_dart_gen \
  packages/native_bridge_kit_android_gen \
  packages/native_bridge_kit_ios_gen \
  packages/native_bridge_kit_gen; do
  (
    cd "$package"
    dart pub get
    analyze_paths=(lib)
    if [[ -d bin ]]; then
      analyze_paths+=(bin)
    fi
    if [[ -d test ]]; then
      analyze_paths+=(test)
    fi
    dart analyze "${analyze_paths[@]}"
    if [[ -d test ]]; then
      dart test
    fi
  )
done

(
  cd packages/native_bridge_kit_cli
  dart run bin/drift_check.dart --project-root ../.. --fail-on-drift
)

(
  cd examples/device-info-app
  flutter analyze --no-fatal-infos
  flutter test
)
