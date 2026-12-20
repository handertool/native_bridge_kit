# Pub.dev Release Recovery Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publish the remaining v0.1.6 packages safely and prevent shared-artifact races in future releases.

**Architecture:** Keep `dart-lang/setup-dart/.github/workflows/publish.yml@v1`, serialize its package jobs, and derive a validated package selection from a recovery-tag suffix. Ordinary release tags publish all packages; recovery tags publish only the selected packages.

**Tech Stack:** GitHub Actions YAML, Bash, Dart reusable publish workflow, pub.dev OIDC.

**Spec:** `docs/superpowers/specs/2026-12-20-pub-release-recovery-design.md`

## Global Constraints

- Keep the existing Dart reusable publisher and pub.dev OIDC trust.
- Do not change package contents, versions, or already-published releases.
- Do not retry `native_bridge_kit_annotation`, `native_bridge_kit_android_gen`, or `native_bridge_kit_dart_gen` at 0.1.6.
- Recover only `native_bridge_kit`, `native_bridge_kit_ios_gen`, `native_bridge_kit_gen`, and `native_bridge_kit_cli`.
- Ordinary release tags must continue to publish all packages.
- Publication must use tag-push events; pub.dev rejects `workflow_dispatch` publishing.

## Review Focus

- **Shared archive collisions:** only one reusable publisher may run at a time; verify the recovered run publishes each intended package.
- **Unrecognized package names:** a recovery tag with an unknown package must fail before any publish job starts; verify with the selector test.
- **Malformed recovery tags:** empty entries, invalid separators, and incomplete suffixes must fail closed instead of selecting all packages; verify with the selector test.
- **Skipped dependencies:** selected jobs must still run after unselected jobs are skipped; verify the four-package recovery run.
- **Publish failure propagation:** a failed selected publisher must prevent downstream packages from publishing; inspect job conditions and dependency order.
- **Normal release trigger:** ordinary tag pushes must select all packages; verify the selector output without triggering duplicate v0.1.6 publication.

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
- Produces: a selector script that reads `GITHUB_REF_NAME`, writes the comma-separated package selection to `GITHUB_OUTPUT`, and serialized publisher jobs whose conditions permit skipped unselected predecessors but stop after failures.

- [ ] **Step 1: Write the failing recovery-tag selector test**

Test that an ordinary version tag selects `all`; a recovery tag with the exact four package names selects those names; and unknown names, empty entries, malformed suffixes, and empty values are rejected.

- [ ] **Step 2: Verify the selector test fails**

Run: `.github/scripts/test-select-publish-packages.sh`.
Expected: FAIL because `.github/scripts/select-publish-packages.sh` is not implemented.

- [ ] **Step 3: Implement and verify package selection**

Implement `.github/scripts/select-publish-packages.sh` to parse `v<version>-recover-<package>+<package>...`, validate exact package names, reject malformed recovery tags, and write `packages=<selection>` to `GITHUB_OUTPUT`. Ordinary version tags write `packages=all`.

Run: `.github/scripts/test-select-publish-packages.sh`.
Expected: all valid selectors pass and malformed/unknown selectors fail.

- [ ] **Step 4: Serialize tag-triggered package publishing**

Remove `workflow_dispatch`. Add a validation job that checks out the repository and invokes the selector script. Pass its `packages` output to each publisher condition. Chain the reusable publishing jobs in dependency order: annotation, runtime, Dart generator, Android generator, iOS generator, umbrella generator, CLI. Conditions must allow selected jobs to proceed after intentionally skipped jobs while preventing downstream publishing after a failure or cancellation.

- [ ] **Step 5: Validate the workflow definition**

Run: `actionlint .github/workflows/publish.yml` when available, plus `git diff --check`.
Expected: no workflow syntax or whitespace errors.

- [ ] **Step 6: Commit and push the tag-based recovery workflow**

Commit the workflow, selector/test scripts, and approved design/plan documents, then push to `main` using the `handertool` Git credential.

- [ ] **Step 7: Publish only the missing v0.1.6 packages**

Create and push `v0.1.6-recover-native_bridge_kit+native_bridge_kit_ios_gen+native_bridge_kit_gen+native_bridge_kit_cli`.
Expected: those four jobs publish their matching archives in sequence; the three already-published packages are skipped.

- [ ] **Step 8: Verify publication**

Inspect the completed workflow and each package’s pub.dev versions. Expected: all seven packages list v0.1.6, and every selected job log names the package matching its configured working directory.
