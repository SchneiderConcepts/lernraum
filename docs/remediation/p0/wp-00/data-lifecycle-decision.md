# WP-00 · Data lifecycle for WP-02

**HOLD · PRIV-01–04, SEC-01/02, LEG-01.** Decisions concern event triggers. No statutory or operational period is set. Use the [flow inventory](../../../audits/p0-baseline/data-flow-inventory.md) for field-level detail. Current paths below are relative to application support from `lib/main.dart`.

## Disposition inventory

Location | Current contents and lifetime | Proposed control and verification
---|---|---
profiles.json, profiles.tmp | ProfileStore v1 ID, alias, current grade and optional original grade, replaced on save | Remove selected record and residual staging, verify remaining IDs including duplicate names
workspace.json and settings/workspace.json, each with .tmp suffix during replacement | Checkpoints v1. First holds drafts, attempts, inputs and cursors. Second holds per-profile display/time preferences, personalization, rewards, practicePlan and spellingNotebook words and sentences | Clear both profile prefixes, derived plans, notebook entries and in-memory queues. Test interrupted replace and fresh reload
Shared settings in settings/workspace.json | Pre-profile defaults, api and apiUsage can survive profile removal | Separate device reset from learner removal. Clear on decommission, check no learner-derived fallback
report/guardian.json | Current recipient, wrapped access and optional recovery material, generation pointer | Preserve for other learners. Inventory all wrappers and codes at authorized whole-store retirement
report/observations.jsonl and `observations-<generation>.jsonl` under report/ | Legacy unnumbered and subsequent encrypted journals. Active generation selected by enrollment, observations include task, day, attempts and assistance | Verify authorized current rewrite by learner and recompute recommendations. Analysis window never implies deletion
`report/archive-before-<generation>.json` | New-report flow saves prior enrollment linking to earlier journal and potentially recovery wrapper. Old codes may still unlock history | Enumerate chain, legacy root, orphan files and failures. Reconcile every journal and wrapper before claiming disposal
report/guardian.tmp, journal.tmp, `archive-before-*.tmp` and guardian/journal lock files in report/ | Enrollment, journal rewrite and reset staging, coordination files | Under exclusive maintenance reconcile pending writes, inspect crash remnants, never treat a lock file as proof of completed deletion
Memory, OS temp, keyboard, clipboard, speech and diagnostics | Open prose, scratch work, sessions, API authorization, generated access/recovery codes, temporary Piper audio, screenshots or crash traces | Discard app buffers and owned temporary files, disable copy in B, test previews, keyboard learning, assistive echoes, logs and crash recovery. External history may persist
Transfer payload, transfer code, destination installation | Guardian export includes current history and optional personalization. Import creates a new ID. Recipient, clipboard and transport control copies | Disable in B. For future transfers track permitted recipients separately, request independent deletion and document unverifiable copies
knowledge/ and bundled assets | Public signed revisions can persist separately | Exclude from learner purge only after verifying no learner content. Block overrides in B
OS backups, sync and migration | Android manifest and backup_rules.xml request exclusions, iOS AppDelegate attempts exclusion, desktop copies uncertain | Verify physical cloud restore and device transfer per target. Require clean reprovisioning after unexpected restore. App cannot revoke snapshots, forensic remnants or independent backups
Outside native storage | Prototype localStorage and caches, website downloads, contact mail, logs and backups, separate study notes, linkage and consent | Exclude prototype/site from B. Each responsible operator documents retention and withdrawal separately, including backup rotation and exceptions

Source anchors under lib/infrastructure include `profile_store.dart`, `checkpoints.dart`, `report_vault.dart:250–354,402–558`, `transfer.dart` and `local_speech.dart`. See also `lib/view/guardian_credentials.dart` and `lib/view/profile_maintenance.dart`.

## Decision options

- **B default** — session-only fixed alias, no enrollment, notes, exports, persisted settings or reports. Discard on stop, withdrawal, background, timeout or process loss. Verify empty restart. No cross-session measurement. Keep any external observer record separately authorized and minimized or collect none.
- **Longitudinal alternative** — approve purpose, owner, trigger, review date, maximum period, withdrawal handling, recipients and backup expiry for each class before enabling it. Prefer no archives on new restricted installations. Reset is a distinct action from erasure. Decline persistence while decisions are missing.
- **Existing mixed histories** — authorized selective rewrite across every accessible generation with validated preservation of siblings, or separately authorized whole-generation disposal when all affected records qualify. Preserve required chain continuity. If unavailable keys, broken linkage, legal holds or other learners prevent disposal, restrict access, record exception, responsible owner and next review privately. Show incomplete status. Never silently discard another learner's archive.

## Deletion contract and acceptance

Current `GuardianController.deleteReport` replaces current history only. `deleteProfile` combines this with `AppController.removeProfile` across several stores. Removal from active use means immediate access revocation. Logical deletion means verified absence from live records after reload. Archive disposal requires separate evidence for older journals, wrappers and staging. Cryptographic erasure would require independent proof that every usable key, wrapper and recoverable copy for the target is irretrievable without affecting others. Shared recipients, code rotation and file unlinking cannot establish this here. Do not redesign the vault.

For persistent deployments authorize the scope, block writes, record minimal resumable operation state, reconcile files under lock and verify before reporting success. Retry idempotently after failure. Prevent restoration of withdrawn data via controlled restore reconciliation or reject restoration entirely. Retire operation records under their own approved policy.

Use distinct synthetic markers for two learners, two resets and a v1 fixture. Trace report-only clearing, profile deletion, withdrawal, device retirement, old credentials, missing archive, disk failure at each write, concurrent append, crash, relaunch, reinstall and restore. Require survivor data unchanged, no stale plan or reappearing marker, explicit exceptions for every unresolved copy and no false success. Independent privacy witness records locations and outcomes privately.
