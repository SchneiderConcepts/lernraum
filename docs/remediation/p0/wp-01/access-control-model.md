# WP-01 access inventory • before implementation

Path | Data and capability needed
---|---
main → ProfileStore.read, both Checkpoints.load, ReportVault.isEnrolled | private bootstrap, no automatic learner
HomePage → profile dialog, chooser, AppController.select/createProfile | approved adult roster, explicit handoff including same-name entries
GuardianPage → GuardianController → vault session, Transfer, maintenance | device approval separate from report code, archive/recovery, grade, delete, import, restorePersonalization, seedRouting. Practice and curriculum shortcuts also switch learner
Home, display, world, companion, dino, notebook → AppController | one ID for preferences, rewards, scenes, discoveries, spelling and last lesson. Device defaults and API usage are shared
LearningSessionController + route observer → daily timer, pause, creditLearningUnit | foreground timing and delayed rewards bound to old graph
Round, Curriculum, Discovery, workshops, foundations and practice → callbacks, roundDraft, saveDraft, checkpoints.read | grade-qualified resume, attempts, inputs, delayed saves
AppController.saveObservation → writer, routing, recommendations | append only, delayed dino, discoveries and practicePlan writes. Adult reads use separate vault path
ReadAloud, CompanionPanel, navigation and lifecycle observers | stop speech, invalidate assistance, dispose dialogs, focus, callbacks and timers on exit

## Implemented trust boundary

The trusted composition root is main.dart with its bootstrap.dart part. It resolves a constant selector before resolving a workspace. SessionGate owns SessionAccess and the DeviceApproval callback. A positive platform result admits a custodian to the roster. Exclusive control of the enrolled device factors is an operator assumption. There is no proof of parenthood, individual identity or consent. Never let a learner use the roster unattended.

ProfileGrant is final with a library-private constructor, no encoder, no public issuer reference and no token parser. Validation requires the very same object, matching issuer revision and an unexpired monotonic deadline. The authority is injected code, not a sandbox for hostile Dart. An attacker able to replace composition, supply another issuer, use dart:io or modify a running process is outside this boundary.

Actor | Available through app composition | Denied
---|---|---
Locked visitor | Device challenge, cancel, retry | Roster, routes, reports, aliases, progress
Approved adult | Roster, create, choose, shared defaults, initiate guardian flow | Read encrypted observations without separate code
Adult with current report session | Report access, archive with additional credential, transfer, recovery and maintenance under existing vault controls | Continuing report access after handoff
Learner | Single profile, lesson state, draft, cursor, preferences, companion, rewards, notebook, practice, append via writer | Roster, select, create, remove, grade change, import/restore, report controller and decryption
Synthetic fixture | Explicit debug-only store and controller constructors and debug development approval injection | Non-debug fixture use, injected approval in rehearsal

The authorized AppController checks store bindings. Learner construction requires exactly one matching record. Its private settings adapter and exposed scoped draft adapter reject foreign keys. Shared appearance is a read fallback. The development model adapter can read device configuration and update its shared budget, cannot change configuration after binding and never exposes the settings store. Rehearsal omits this adapter. PracticeCursor rechecks access before using its local cache. Old lesson controllers can compute in their detached graph, with no route or active persistence capability in the replacement graph.

ProfileStore validates duplicate, empty, reserved and path-ambiguous IDs. Shared v1 files require parsing a complete container and retaining sibling entries during replacement. Only the matching profile is returned in a learner scope. Checkpoints filters reads and validates writes again before staging and replacement. An ID is a lookup parameter. A scoped writer checks ID, role and lifetime before work and at the append boundary. Existing GuardianSession owns decryption. GuardianController.lock closes that session before learner composition. Locking a report alone leaves only the separately approved adult roster until its own expiry or exit.

No format migration. No isolation against other processes, file browsing, shared device factors, backups, screenshots, OS speech queues or a compromised account. Persistent same-account sibling use remains unsupported. Prefer separate locked OS users with independently verified provisioning. Identity mapping for ambiguous legacy records requires adult resolution before use. The full existing ID, with ordinal and grade, provides a stable accessible discriminator in the adult confirmation. No new identifier or child secret is collected.
