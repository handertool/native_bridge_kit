# Pub.dev Release Recovery Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publish the remaining v0.1.6 packages safely and prevent shared-artifact races in future releases.

**Architecture:** Keep `dart-lang/setup-dart/.github/workflows/publish.yml@v1`, serialize its package jobs, and derive a validated package selection from the tag. Ordinary release tags publish all packages; exact tag `v0.1.6` publishes only the four missing packages.

**Tech Stack:** GitHub Actions YAML, Bash, Dart reusable publish workflow, pub.dev OIDC.

**Spec:** `docs/superpowers/specs/2026-12-20-pub-release-recovery-design.md`

## Global Constraints

- Keep the existing Dart reusable publisher and pub.dev OIDC trust.
- Do not change package contents, versions, or already-published releases.
- Do not retry `native_bridge_kit_annotation`, `native_bridge_kit_android_gen`, or `native_bridge_kit_dart_gen` at 0.1.6.
- Recover only `native_bridge_kit`, `native_bridge_kit_ios_gen`, `native_bridge_kit_gen`, and `native_bridge_kit_cli`.
- Ordinary release tags must continue to publish all packages.
- Publication must use tag-push events and the exact `v0.1.6` ref; pub.dev rejects `workflow_dispatch` and suffixed recovery tags.

## Review Focus

- **Shared archive collisions:** only one reusable publisher may run at a time; verify the recovered run publishes each intended package.
- **Published package versions:** `v0.1.6` must select only the four unpublished packages; verify with the selector test.
- **Unsupported recovery suffixes:** suffixed tags must fail closed instead of selecting all packages; verify with the selector test.
- **Skipped dependencies:** selected jobs must still run after unselected jobs are skipped; verify the four-package recovery run.
- **Publish failure propagation:** a failed selected publisher must prevent downstream packages from publishing; inspect job conditions and dependency order.
- **Normal release trigger:** ordinary tag pushes must select all packages; verify the selector output without triggering duplicate publication.
- **Exact OIDC ref:** the publishing run must report `v0.1.6` exactly; verify the run is triggered by the force-updated exact tag.

---

### Task 1: Serialize and Select Package Publications

**Files:**
- Modify: `.github/workflows/publish.yml`
- Create: `.github/scripts/select-publish-packages.sh`
- Create: `.github/scripts/test-select-publish-packages.sh`
- Include: `docs/superpowers/specs/2026-12-20-pub-release-recovery-design.md`
- Include: `docs/superpowers/plans/2026-12-20-pub-release-recovery.md`

**Interfaces:**
- Consumes: package paths and dependency order already declared in `publish.yml`.
- Produces: a selector script that reads `GITHUB_REF_NAME`, writes the comma-separated package selection to `GITHUB_OUTPUT`, maps `v0.1.6` to the four missing packages, and serializes publisher jobs while allowing skipped unselected predecessors but stopping after failures.

- [ ] **Step 1: Write the failing exact-tag selector test**

Test that `v0.1.6` selects the exact four missing packages; ordinary release and prerelease tags select `all`; and suffixed recovery tags, malformed tags, and unknown refs are rejected.

- [ ] **Step 2: Verify the selector test fails**

Run: `.github/scripts/test-select-publish-packages.sh`.
Expected: FAIL because `.github/scripts/select-publish-packages.sh` does not yet special-case `v0.1.6`.

- [ ] **Step 3: Implement and verify package selection**

Implement `.github/scripts/select-publish-packages.sh` to map exact ref `v0.1.6` to `native_bridge_kit,native_bridge_kit_ios_gen,native_bridge_kit_gen,native_bridge_kit_cli`, reject unsupported recovery suffixes and malformed refs, and write `packages=<selection>` to `GITHUB_OUTPUT`. Other supported version tags write `packages=all`.

Run: `.github/scripts/test-select-publish-packages.sh`.
Expected: all valid selectors pass and malformed/unknown selectors fail.

- [ ] **Step 4: Serialize tag-triggered package publishing**

Keep the tag-only trigger. Add a validation job that checks out the repository and invokes the selector script. Pass its `packages` output to each publisher condition. Chain the reusable publishing jobs in dependency order: annotation, runtime, Dart generator, Android generator, iOS generator, umbrella generator, CLI. Conditions must allow selected jobs to proceed after intentionally skipped jobs while preventing downstream publishing after a failure or cancellation.

- [ ] **Step 5: Validate the workflow definition**

Run: `actionlint .github/workflows/publish.yml` when available, plus `git diff --check`.
Expected: no workflow syntax or whitespace errors.

- [ ] **Step 6: Commit and push the tag-based recovery workflow**

Commit the workflow, selector/test scripts, and approved design/plan documents, then push to `main` using the `handertool` Git credential.

- [ ] **Step 7: Publish only the missing v0.1.6 packages**

Force-update the existing `v0.1.6` tag to the corrected workflow commit and push that exact ref.
Expected: those four jobs publish their matching archives in sequence; the three already-published packages are skipped, and pub.dev accepts the exact tag ref.

- [ ] **Step 8: Verify publication**

Inspect the completed workflow and each package’s pub.dev versions. Expected: all seven packages list v0.1.6, and every selected job log names the package matching its configured working directory.
