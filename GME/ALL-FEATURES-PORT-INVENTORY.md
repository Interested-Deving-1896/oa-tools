# GME: legacy `all-features` → new-generation port inventory

**Status:** inventory and architecture-compatibility checkpoint; no feature payload has been copied yet.  
**Source repository:** `Interested-Deving-1896/penguins-eggs`  
**Source branch:** `all-features`  
**Source commit:** `12f271aafb310522f5c7282993f5535739039e62`  
**Preservation ref:** `preservation/all-features-pre-upstream-2026-11-23` (same commit)  
**Target repository (current name):** `Interested-Deving-1896/oa-tools`  
**Target branch baseline:** `main` at `4ba74929a52ead42231a80ae8acb09ab35291feb`  
**Target generation name:** Penguins-Eggs (new generation)  
**Desired final target branch:** `all-features`

## Goal

Maintain two independently usable variants:

1. **Legacy generation:** keep `all-features` in the legacy repository, preserving its existing history and downstream-only work.
2. **New generation:** create a corresponding `all-features` branch in the new Penguins-Eggs repository, containing features ported and adapted to the new architecture.

The new branch must not be created by resetting, force-pushing, or blindly merging the legacy branch into the new generation. Its branch history should be based on the new generation, with reviewed, attributable port commits.

## Architecture compatibility checkpoint (verified 2026-11-23)

This is a cross-architecture migration, not a same-language branch copy:

- Legacy `all-features` is a Node.js/TypeScript application using oclif; its `package.json` declares Node >=22 and a TypeScript build/test/lint toolchain.
- The target `oa-tools:main` tree has no root `package.json`, `.gitmodules`, or `tsconfig.json`. Its root `Makefile` builds `oa` (C workhorse) and `coa` (Go orchestration layer).
- The new upstream `pieroproietti/penguins-eggs:main` README independently confirms the Go/C "Brain and Muscle" architecture and describes remastering, reinstallation, Krill/Calamares, cross-distribution support, and an MCP interface.
- Therefore legacy TypeScript commands, classes, package scripts, and Node dependencies cannot be assumed to have direct target equivalents. Port behavior through explicit Go/C interfaces, MCP/CLI contracts, or separate compatible services where appropriate. Do not add a parallel Node application to the target merely to make old files compile.
- Target inspection confirmed `Makefile` and `coa/main.go`; direct fetches of root `package.json`, `.gitmodules`, and `tsconfig.json` returned 404. The upstream new-generation README is the source of the architecture description; implementation-level target mapping still requires source inspection.

This checkpoint changes the implementation order: first build a capability-to-new-architecture map, then port a narrow vertical slice end-to-end (interface, implementation, tests, docs, packaging). Avoid bulk copying `src/`, `conf/`, or Node workflow files until each capability has a concrete target design.

## Verified inventory

At the recorded snapshots:

| Measure | Legacy `all-features` | New-generation `main` |
|---|---:|---:|
| Tracked file paths | 1,217 | 410 |

- Exact shared paths: **192**
- Legacy paths absent from the new-generation tree: **1,025**
- Both recursive Git trees were complete (not truncated).
- Legacy source SHA: `12f271aafb310522f5c7282993f5535739039e62`
- New-generation baseline SHA: `4ba74929a52ead42231a80ae8acb09ab35291feb`

These are path-overlap counts, not a claim that shared paths have identical contents or that every legacy-only path is a missing feature.

## Major legacy areas to classify

The source inventory is concentrated in:

- `src/` — 289 files
- `conf/` — 278 files
- `integrations/` — 129 files
- `scripts/` — 109 files
- `.github/` — 93 files
- `addons/` — 42 files
- `DOCS/` — 21 files
- `spacemit/` — 20 files
- `test/` — 20 files
- `dracut/` — 17 files
- `packaging/` — 17 files
- `assets/` — 16 files

The legacy `.gitmodules` records **14 integration submodules plus one os_release test-fixture submodule**: eggs-ai, eggs-gui, immutable-framework, powerwash, incus-platform, kernel-manager, audit, recovery, over-the-air, distrobuilder, stage3, integrations, prefix, pivot, and the os_release fixture. Each integration submodule needs an independent ownership, URL, pinned-commit, license, and compatibility review. Do not replace gitlinks with copied directories or silently change their URLs.

## Porting policy

For each source capability, assign one disposition:

- **PORT:** compatible capability with an identified target location and tests.
- **ADAPT:** preserve behavior but rewrite interfaces, dependencies, or implementation for the new generation.
- **ALREADY-PRESENT:** target already provides equivalent behavior; link evidence and add a parity test if needed.
- **REPLACE:** target has a newer or better implementation; document the replacement and migration path.
- **DEFER:** useful but requires upstream, platform, security, licensing, or dependency work.
- **EXCLUDE:** obsolete, unsafe, generated, binary/release artifact, credential-bearing, or out-of-scope material; record the reason.

Prioritize runtime behavior and user-facing capabilities over copying repository administration machinery. Review source code, workflows, configuration, packaging, docs, tests, and integrations as separate migration classes.

## Required implementation sequence

1. Freeze and verify the source snapshot and record submodule gitlink SHAs.
2. Inventory source and target files by capability, not filename alone; inspect diffs for all 192 shared paths.
3. Build a mapping manifest with source path/commit, target path, disposition, adapter, dependency, owner, and validation evidence.
4. Define the new generation's stable CLI/MCP/API contracts and map legacy command behavior onto those contracts.
5. Port one bounded vertical slice at a time onto a branch based on the new generation. Preserve provenance in commit messages and the manifest.
6. Add or adapt unit, integration, packaging, and platform tests. Validate supported distro/architecture matrices where applicable.
7. Run dry-run conflict detection and verify no secrets, stale release artifacts, or unintended workflow permissions are introduced.
8. Open reviewable PRs in logical batches. Do not merge a batch merely because it applies cleanly.
9. Create the new-generation `all-features` branch only after the port baseline is coherent and validated. Keep it independently maintained and synchronized through GME rules.
10. Verify both variants remain buildable and that backports/forward-ports are traceable.

## Acceptance criteria

- Legacy `all-features` remains intact at its preserved commit and is not rewritten.
- New-generation `all-features` is based on the new generation, not on a legacy reset or unrelated history.
- Every legacy capability has a documented disposition; no unexplained omissions.
- Ported behavior has tests or an explicit, reviewed reason why automated testing is not applicable.
- Submodules and external integrations have pinned, reviewed provenance.
- CI/build/package checks pass for the applicable matrix, with unsupported cases explicitly recorded.
- GME can identify source, target, direction, compatibility rule, and rollback point for every port.

## Safety boundaries

This inventory does not authorize force-pushes, branch deletion, history replacement, credential migration, upstream writes, or blind merges. Existing protected branches and preservation refs must remain untouched. Changes should be opt-in, reviewable, and reversible.
