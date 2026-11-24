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


## First command-level mapping (source and target trees inspected 2026-11-23)

This is an initial evidence-backed map of command surfaces, not yet a semantic parity audit. A matching command name is not proof of equivalent behavior; compare flags, side effects, outputs, failure modes, permissions, and platform support before marking parity complete.

| Legacy command area (src/commands) | New-generation surface observed | Initial disposition | Required follow-up |
|---|---|---|---|
| produce.ts | coa remaster (remaster.go) | ADAPT / candidate ALREADY-PRESENT | Compare all produce modes, clone/homecrypt/fullcrypt behavior, compression flags, output layout, cleanup, and generated ISO contents. |
| adapt.ts | coa adapt (adapt.go) | ALREADY-PRESENT candidate | Verify VM detection and supported display backends; current target implementation tries fixed xrandr outputs and suppresses errors. |
| calamares.ts, krill.ts | coa sysinstall calamares, coa sysinstall krill | ALREADY-PRESENT candidate | Compare installer configuration, partitioning, encryption, bootloader, and post-install behavior. |
| status.ts | coa detect (detect.go) | ADAPT | Target detect is explicitly read-only host/distro reporting; establish which legacy status fields have equivalents. |
| export/* | coa export iso, coa export pkg | ALREADY-PRESENT candidate | Validate remote destination configuration, auth model, cleanup safety, checksums, retries, and non-Proxmox support. |
| kill.ts | coa kill | ALREADY-PRESENT candidate | Compare process selection and termination safeguards. |
| wardrobe/* | coa wardrobe subcommands | ALREADY-PRESENT candidate | Compare catalog format, remote sources, signature/trust model, install/update/rollback behavior. |
| tools/*, setup/* | coa tools, coa tools build/clean | ADAPT | Map every tool and setup action, prerequisites, privilege boundaries, and distro-specific package manager behavior. |
| ai.ts | No direct AI command observed in target command directory | DEFER / ADAPT | Define provider-neutral MCP/API contract and execution boundary before implementation. |
| android/ | No direct Android command observed in target command directory | DEFER | Determine supported Android/GKI/GSI scope and whether this belongs in a separate integration. |
| ipfs.ts, lfs.ts | No direct matching command observed | DEFER / ADAPT | Determine whether content-addressed distribution and large-file handling remain product requirements; define storage abstraction. |
| gui.ts | No direct matching command observed | DEFER | Identify supported UI architecture and avoid importing legacy Ink/React runtime into Go/C without a deliberate design. |
| config.ts, cuckoo.ts, dad.ts, mom.ts, love.ts, st.ts, update.ts | No direct matching command name established | UNCLASSIFIED | Inspect behavior and call graph before deciding whether each maps to existing target packages, needs an adapter, or is obsolete. |

### Target-side command surfaces confirmed

The new-generation Go/C repository currently exposes these command files under coa/pkg/cmd: adapt, detect, export (ISO/package subcommands), kill, remaster, sysinstall (Calamares/Krill), tools (build/clean), version, and wardrobe (get/list/show/wear). This means the target already has meaningful overlap with the legacy command vocabulary. The next work must be behavior-level comparison, not duplicating those commands.

### Important implementation observations

- coa remaster detects the distro, loads a Brain profile, generates an execution plan, ensures bootloaders, generates exclusions, and invokes the C oa engine. It has --mode, --path, and --stop-after flags. Do not assume this yet matches every legacy eggs produce option.
- coa detect documents itself as read-only and prints distro/family/codename/release fields.
- coa adapt currently tries xrandr --output Virtual-0..Virtual-3 --auto and ignores errors. This is a narrower implementation than a general VM/display adaptation claim unless proven otherwise.
- coa sysinstall is a parent command with Calamares and Krill children, matching the legacy installer command families at a high level.
- coa export currently contains hard-coded remote host/path constants in export.go; this is a configuration/security portability issue to resolve before claiming export parity or enabling unattended production use.
- Command source inspection has not yet covered all legacy command bodies or all target package internals. No behavior has been declared fully equivalent on command-name matching alone.


## Behavior-level audit: remaster, installers, cleanup, and export (2026-11-23)

The following source files were inspected directly. These findings supersede any implication that matching command names establish parity.

| Capability | Legacy behavior observed | New-generation behavior observed | GME disposition / blocker |
|---|---|---|---|
| Produce / remaster | `produce.ts` exposes addons, basename/prefix, FDT, clone, homecrypt/fullcrypt, hidden, kernel, links, max/pendrive/standard compression, release, script, theme, yolk renewal, exclusions, root-home inclusion, and interactive/verbose controls. It performs root checks, addon/link/FDT/kernel/theme validation, configuration refresh, and calls Ovary fertilization/production. | `coa remaster` exposes only `--mode` (standard/clone/crypted), `--path`, and `--stop-after`; loads a Brain profile, generates a plan, ensures bootloaders, generates exclusions, and invokes `oa`. | **ADAPT / incomplete.** Create a flag-to-contract matrix and verify mode semantics, encryption, compression, addons, FDT, output naming, cleanup, generated artifacts, and script mode. Do not claim full produce parity. |
| Calamares setup | Legacy `calamares.ts` supports install, remove, nointeractive, policies, release cleanup, theme/branding selection, package-manager operations, persisted `force_installer` setting, and Incubator configuration. | `sysinstall_calamares.go` loads a profile, prepares bootloader scripts, runs setup, generates partition/user/display-manager/remove-user/branding config, and launches Calamares. | **ADAPT / incomplete.** The inspected Go command does not expose legacy install/remove/policies/release flags or demonstrate equivalent persisted installer selection and theme resolution. |
| Krill installation | Legacy `krill.ts` reads `/etc/penguins-eggs.d/krill.yaml`; supports Btrfs, chroot, crypted install, domain, halt, IP/random hostname, nointeractive, swap choices, Proxmox mode, partition replacement, testing, unattended and verbose. It checks replacement partition size and requires a live environment (except testing). | `sysinstall_krill.go` simply privilege-checks and calls `krill.Run()`; no corresponding flags/config/preflight are visible at this command boundary. | **ADAPT / unverified.** Inspect the Go Krill package and establish equivalent options, destructive-disk safeguards, live-environment gate, config schema, and tests before claiming parity. |
| Kill / cleanup | Legacy `kill.ts` loads Settings, checks free space and whether snapshot mount is active, then requires confirmation unless `--nointeractive`; delegates cleanup using configured snapshot directory/mount and optional `--isos` remote ISO deletion. | `coa kill` runs `oa cleanup`, then unconditionally runs `rm -rf /home/eggs` and removes `/var/log/oa-tools.log`. | **NOT EQUIVALENT; safety blocker.** Fixed-path recursive deletion must be guarded by validated workspace ownership/path, mount and symlink checks, explicit confirmation/dry-run, and tests. Do not wire unattended cleanup or represent this as a legacy-compatible replacement until reviewed. |
| ISO export | Legacy export family was not fully inspected in this pass; no parity conclusion is made. | `export_iso.go` selects newest matching ISO by modification time, starts SSH multiplexing but ignores connection startup errors, optionally executes remote wildcard cleanup, then SCPs the ISO. Shared constants hard-code `root@192.168.1.2`, Proxmox ISO path, package path, and `/home/eggs`. | **ADAPT / not production-ready.** Add validated configuration, non-root least-privilege guidance, SSH host-key handling, connection failure propagation, safe remote path handling, transfer verification/checksums, and explicit cleanup safeguards. |
| Package export | Legacy export family was not fully inspected in this pass; no parity conclusion is made. | `export_pkg.go` chooses package patterns by distro family, optionally remotely removes matching files, and SCPs packages; it logs individual failures but does not return a structured aggregate failure to the command. | **ADAPT / not production-ready.** Share hardened transport/configuration with ISO export; test distro mapping, partial failures, cleanup scope, checksums, and non-Proxmox destinations. |

### Additional verified details and limits

- Legacy `produce.ts` performs an explicit full-encryption distro/codename gate and warns users to test in a test environment. The inspected target remaster command's `crypted` mode does not, by itself, prove equivalent policy or safety.
- Legacy `krill.ts` imports an HTTPS agent with `rejectUnauthorized: false`. This is a security concern in the source implementation and must not be copied into the Go port; use normal certificate verification and explicit trust configuration.
- Target `adapt.go` silently ignores all four fixed XRandR output errors and then logs success. The legacy command also tries those four outputs, but likewise does not report individual failures. This is a narrow shared behavior, not general VM display adaptation.
- Target `kill.go`'s fixed `rm -rf` path and unconditional log removal are materially different from the legacy configured/confirmed cleanup flow. Treat as a safety blocker, not a cosmetic discrepancy.
- Target export uses fixed host/path constants and shells out to SSH/SCP. ISO export's SSH master startup result is ignored; package export logs transfer errors but continues. Neither implementation currently demonstrates checksums, retries, structured aggregate failure, or verified destination configuration.
- This audit inspected command entrypoints, not all called package internals. It does not establish complete implementation behavior, runtime correctness, or tests. Any parity claim requires deeper call-graph review and executable tests.



## Deep package audit: Krill and Calamares (2026-11-23)

Inspection continued beyond command entrypoints into `coa/pkg/krill`, `coa/pkg/calamares`, `coa/pkg/engine`, and `coa/pkg/pilot`. This revealed additional release-blocking gaps.

### Krill is currently a UI prototype, not an installer

Target `coa/pkg/krill/krill.go` currently:
- Initializes the UI with hard-coded sample values (Debian 13, Italian keyboard, `eth0`, example static network values, `/dev/nvme0n1`, ext4, sample user credentials, Europe/Rome).
- Advances through welcome/keyboard/network/disk/users/summary screens by pressing Enter; there are no input controls in the inspected model to edit those values.
- Displays a disk-erasure warning, but the inspected code does not perform partitioning, formatting, user creation, bootloader installation, filesystem copying, or OS installation.
- Simulates installation progress by incrementing a percentage on a timer; it is not connected to an installer backend.
- `Run()` explicitly comments that reading real configuration and passing real data into the model is future work.

**Disposition: NOT IMPLEMENTED / critical blocker.** Do not expose this as a functional installer, and do not map legacy Krill capabilities to it as ALREADY-PRESENT. The Go Krill implementation needs a real backend, validated configuration, interactive/editable forms, destructive-operation confirmation, execution, rollback/error handling, and VM-backed integration tests before it can be considered a port.

### Calamares configuration has security and correctness concerns

Target `coa/pkg/calamares/prepare-user-conf.go` generates a Calamares users configuration with:
- `allowWeakPasswords: true`
- `allowWeakPasswordsDefault: true`
- `minLength: -1`
- `minclass: 0`
- dictionary and username checks disabled.

This removes password-strength enforcement by default. **Security review required:** use secure defaults and make any relaxation an explicit, documented, user-selected policy rather than a silent default.

Target `prepare-partition-conf.go` currently generates a fixed 100% root partition layout, chooses the first detected filesystem candidate, and writes LUKS generation `luks1`. This is not evidence of parity with the legacy installer’s Btrfs, swap, replacement-partition, encryption, or user-selected partition behavior. Verify generated configuration against actual Calamares schema and distro profiles, and add validation tests before installation use.

Target `setup.go` removes the installer staging root with `os.RemoveAll(oaInstallerRoot)` before extracting assets. Confirm the constant resolves only to a dedicated application-owned staging directory; add path/symlink checks and failure-safe staging before treating setup as safe.

### Remaster plan / user identity concerns

Target `coa/pkg/engine/generate_plan.go` injects a default live user when a profile defines no users, including a hard-coded password hash. It also overwrites each configured user's group list with host-mirrored groups. These behaviors need explicit security and reproducibility review:
- Do not ship a reusable default password/hash in generated live images.
- Ensure host group mirroring is an intentional, allowlisted policy and cannot unintentionally grant elevated groups.
- Test generated plans for secret exposure, deterministic output, and least privilege.

### Revised parity disposition

The earlier high-level table's Calamares and Krill entries remain **candidate overlaps only**. Krill is now classified as **NOT IMPLEMENTED / critical blocker** based on the target package source. Calamares is **ADAPT / security review required**, not equivalent. No runtime implementation or tests were changed in this audit pass.


## CI execution audit: PR #13 (2026-11-23)

The PR's current CI is not green. Workflow runs associated with inventory commit `620533218a426cd055a90df14f86d83fcd00dc49` include the following observed results (the jobs checked out GitHub's synthetic PR merge commit `424cb3fa0a3a3cb361d0b47fbb18dd37c35d055e`):

- PR Automation completed successfully; this validates the automation workflow only, not the application build or migration.
- The Arch Linux Vagrant build failed before its test script could run: the runner shell reported `vagrant: command not found` when the workflow attempted `vagrant ssh`. This is a CI runner provisioning/dependency issue unless a prior setup step is added or the test is moved to an environment with Vagrant installed.
- The Debian 13 Vagrant build provisioned a guest and built/ran the CLI help checks, but the remaster integration step failed with `Impossibile caricare il Brain Profile: nessuna configurazione brain trovata nei percorsi previsti`. The workflow's setup step writes the literal placeholder text `brain_profile_configuration_content` to `~/.config/coa/brain_profile.yaml`; file existence alone does not establish a valid Brain profile, and the guest did not find a usable profile at its expected search locations.
- Other distribution matrix jobs also reported failures in the run list; their individual logs still need classification before attributing a common root cause. Ubuntu 26.04 was still in progress at the time of this audit.

### CI remediation / acceptance

1. Provision Vagrant and its provider explicitly on hosted runners, or run the Vagrant matrix on a supported self-hosted runner; fail early with a clear dependency diagnostic.
2. Replace placeholder Brain profile content with a minimal schema-valid, distro-appropriate fixture, install it into the guest at the exact path the Go loader reads, and add a unit test for profile discovery/validation.
3. Separate CLI smoke tests from destructive/long-running remaster integration tests so missing test infrastructure cannot be mistaken for product regressions and so integration failures remain diagnosable.
4. Capture and classify each distro failure independently; do not retry failures blindly until the cause is understood.
5. Require a green relevant build/test matrix before changing this PR from draft or using it as a migration baseline.

These are observed CI harness failures and one product/configuration integration failure; they do not establish that all target code is broken, nor do they validate the port. No workflow or runtime code was changed during this audit update.


### Additional distro-matrix log samples

Further log inspection on the same CI attempt found:

- Fedora 43 failed its preflight because the workflow expected `/vagrant/brain/profile`, which was absent in the checked-out workspace. This is a fixture/path wiring failure; it is distinct from the Debian guest-side profile-discovery failure.
- Alpine 3.23, Ubuntu 26.04, and Rocky Linux 10 each reached the guest command sequence (`oa --help`, `coa --help`, then `coa remaster --mode clone`) and exited with status 255 during the remaster SSH command. The captured log tail does not expose the underlying guest-side diagnostic, so the cause remains **unclassified**; collect verbose Vagrant/SSH output and guest logs before assigning blame.
- These samples show the matrix has multiple independent test-harness/profile/guest-execution issues. They do not justify suppressing or skipping distro coverage. Fix the shared setup where evidence supports it, and retain per-distro diagnostics for the remaining failures.


## Security finding: legacy `status` output is not safe to reproduce

A direct inspection of legacy `src/commands/status.ts` and its `src/krill/components/information.tsx` implementation shows that `eggs status` renders configured live-user credentials and the root password (`user_opt/user_opt_passwd` and `root_passwd`) in clear text as part of its normal information screen. The `--verbose` flag controls logging verbosity; it does not gate those credential fields.

The new-generation `coa detect` command is a read-only host/distro diagnostic and does not expose those settings. This is a safer architectural distinction, not a parity defect to close by copying the legacy output. The migration disposition for the credential-display portion is **EXCLUDE**: never print passwords or password-equivalent material in status/detect output, including under verbose mode. If operators need configuration diagnostics, expose only presence/validity indicators and redact values. Add a security regression test before expanding this surface.

The legacy information screen also reports snapshot paths and names, kernel/initrd paths, distro compatibility, CPU details, UEFI state, container/chroot/host context, init system, and installer availability. These may be considered individually for safe, read-only equivalents, but none should be assumed equivalent merely because both commands are diagnostic.

Evidence:
- Legacy source: `Interested-Deving-1896/penguins-eggs:all-features`, `src/commands/status.ts`
- Legacy renderer: `src/krill/components/information.tsx`
- Target source: `Interested-Deving-1896/oa-tools:gme/port-all-features-inventory`, `coa/pkg/cmd/detect.go`
