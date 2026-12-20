# Pub.dev Release Recovery Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publish the remaining v0.1.6 packages safely and prevent shared-artifact races in future releases.

**Architecture:** Keep `dart-lang/setup-dart/.github/workflows/publish.yml@v1`, serialize its package jobs, and add a validated manual package selector. Push-tag runs continue publishing all packages; manual recovery runs publish only the selected packages.

**Tech Stack:** GitHub Actions YAML, Bash, Dart reusable publish workflow, pub.dev OIDC.

**Spec:** `docs/superpowers/specs/2026-12-20-pub-release-recovery-design.md`

## Global Constraints

- Keep the existing Dart reusable publisher and pub.dev OIDC trust.
- Do not change package contents, versions, or already-published releases.
- Do not retry `native_bridge_kit_annotation`, `native_bridge_kit_android_gen`, or `native_bridge_kit_dart_gen` at 0.1.6.
- Recover only `native_bridge_kit`, `native_bridge_kit_ios_gen`, `native_bridge_kit_gen`, and `native_bridge_kit_cli`.
- Push-tag releases must continue to publish all packages.

## Review Focus

- **Shared archive collisions:** only one reusable publisher may run at a time; verify the recovered run publishes each intended package.
- **Unrecognized package names:** manual selection must fail before any publish job starts; dispatch an invalid selection and verify validation fails.
- **Skipped dependencies:** selected jobs must still run after unselected jobs are skipped; verify the four-package recovery run.
- **Publish failure propagation:** a failed selected publisher must prevent downstream packages from publishing; inspect job conditions and dependency order.
- **Normal release trigger:** tag pushes must select all packages; inspect the default selection path without triggering duplicate v0.1.6 publication.

---

### Task 1: Serialize and Select Package Publications

**Files:**
- Modify: `.github/workflows/publish.yml`
- Include: `docs/superpowers/specs/2026-12-20-pub-release-recovery-design.md`
- Include: `docs/superpowers/plans/2026-12-20-pub-release-recovery.md`

**Interfaces:**
- Consumes: package paths and dependency order already declared in `publish.yml`.
- Produces: `workflow_dispatch` input `packages`, a validation job accepting `all` or exact package names, and serialized publisher jobs whose conditions permit skipped unselected predecessors but stop after failures.

- [ ] **Step 1: Add a manual package selector and validate its values**

Add a string input named `packages` with default `all`. Validate comma-separated selections against the seven exact package names before any publisher job runs. Reject empty, unknown, or malformed selections.

- [ ] **Step 2: Serialize package publishing**

Chain the reusable publishing jobs in dependency order: annotation, runtime, Dart generator, Android generator, iOS generator, umbrella generator, CLI. Add package-selection conditions that allow selected jobs to proceed after intentionally skipped jobs while preventing downstream publishing after a failure or cancellation.

- [ ] **Step 3: Validate the workflow definition**

Run: `actionlint .github/workflows/publish.yml` when available; otherwise verify the pushed workflow is accepted by GitHub Actions through the dispatch run.
Expected: no workflow syntax or expression errors.

- [ ] **Step 4: Commit and push the workflow repair**

Commit the workflow and approved design/plan documents, then push to `main` using the `handertool` Git credential.

- [ ] **Step 5: Run the selector validation test**

Run: `gh workflow run publish.yml --repo handertool/native_bridge_kit --ref main -f packages=unknown_package`.
Expected: the selection-validation job fails and every publisher job is skipped.

- [ ] **Step 6: Publish only the missing v0.1.6 packages**

Run: `gh workflow run publish.yml --repo handertool/native_bridge_kit --ref main -f packages=native_bridge_kit,native_bridge_kit_ios_gen,native_bridge_kit_gen,native_bridge_kit_cli`.
Expected: those four jobs publish their matching archives in sequence; the three already-published packages are skipped.

- [ ] **Step 7: Verify publication**

Inspect the completed workflow and each package’s pub.dev versions. Expected: all seven packages list v0.1.6, and every selected job log names the package matching its configured working directory.
