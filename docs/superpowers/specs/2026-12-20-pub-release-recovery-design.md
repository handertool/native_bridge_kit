# Pub.dev release recovery design

## Intent

Ensure each package release publishes the archive built for that package, and allow recovery of a partially published release without retrying versions that already exist. The v0.1.6 release currently has annotation, Android generator, and Dart generator versions published; runtime, iOS generator, umbrella generator, and CLI remain unpublished. pub.dev rejects `workflow_dispatch` and recovery-tag suffixes; its trusted publisher requires the exact `v0.1.6` tag.

## Goals and non-goals

- Serialize package publication so the reusable workflow's shared `package-archive` artifact cannot be overwritten by parallel jobs.
- Add an exact-tag recovery selector so the four remaining v0.1.6 packages can be published without retrying existing versions.
- Keep using the maintained Dart reusable publisher and its existing pub.dev OIDC trust.
- Keep publication on tag-push events and use the exact `v0.1.6` ref; do not use `workflow_dispatch` or a suffixed recovery tag.
- Do not change package contents, versions, or already-published releases.
- Do not replace the publisher with custom archive/authentication logic.

## Approaches

1. **Serialize reusable publishing and special-case the exact release tag (selected).** Chain the reusable package jobs so each archive is uploaded and published before the next package starts. Ordinary release tags publish all packages; exact tag `v0.1.6` selects only the four missing packages for this recovery. This preserves the tag-push OIDC policy and addresses both the artifact race and this partial-release recovery.
2. **Replace the reusable workflow with a custom publisher.** Build and publish archives in repository-owned steps with unique artifact names. This offers more control but duplicates upstream publishing/authentication behavior and risks incompatibility with the current pub.dev trusted-publisher configuration.

## Design

Keep the existing tag trigger and Dart reusable workflow. Serialize the jobs in package dependency order, preserving the annotation prerequisite and ensuring the umbrella generator is published only after its component generators. The selector maps exact ref `v0.1.6` to the four missing packages; ordinary version tags select all packages, and unsupported recovery suffixes fail closed. Use job conditions that allow selected jobs to proceed past intentionally skipped jobs while stopping after a failed publish.

For v0.1.6 recovery, force-update the existing `v0.1.6` tag to the corrected workflow commit, then push that exact tag to trigger publication. The tag is special-cased to publish `native_bridge_kit`, `native_bridge_kit_ios_gen`, `native_bridge_kit_gen`, and `native_bridge_kit_cli` only. No package contents or versions change. Verify each package's pub.dev version and the package name in each publish log after the workflow completes.

## Constraints and remaining calls

Package versions on pub.dev are immutable. The already-published annotation, Android generator, and Dart generator must not be retried. The implementation must preserve the reusable workflow path and exact tag ref so the configured OIDC publisher remains applicable. The exact tag parsing and job conditions are implementation details.
