# WP-01 • Profile isolation and session authorization

**HOLD • 2027-01-02 • Implementation evidence for stage A only.** Controlled adult rehearsal with invented data only. No independent sign-off. No permission for children, deployment or release.

Branch `codex/lernwelten-faecherpfad`, HEAD `05d0dfba736e639733e5415b7199e5aef865ce74`, version `0.9.4+17`. Tracked baseline and index initially identical to the audited SHA. Nine audit and eight WP-00 documents initially untracked, preserved in place. See [SHA-256 inventory](historical.sha256). No newer implementation divergence to reconcile. The present request authorizes WP-01 despite the earlier handover reserving that decision.

## What changed

One composition root resolves LERNRAUM_MODE before opening protected stores. Missing mode defaults to development only in debug. Explicit development requires debug. Rehearsal opens a fresh temporary directory per launch, excludes the model adapter and requires real device approval. Unknown or compound values, missing non-debug selection, pilot and general availability stop before store creation. Existing CI release commands omit this selector. They can compile an app that refuses entry. No workflow changes or promotion claims.

The approved adult checks the roster privately, confirms a stable profile ID and hands over only after the learner home appears. Cancel returns to the approved roster. Use exit to lock it. Changing learners ends access first. Report shortcuts also require handoff. Adult report access ends before lesson composition. The separate device and vault protections remain necessary. [Access paths](access-control-model.md) and [ordering](session-state-model.md) describe scope.

No learner-file conversion, automatic assignment, deletion on upgrade, dependency, crypto, platform permission, prototype, lesson or answer changes. Existing local v1 records remain in the application support directory accessible through the protected development path. Rehearsal intentionally does not import them. Use a clean isolated OS account for invented data. File isolation and migration of mixed ownership are unresolved.

## Scope decisions and residual risk

* WP-00 proposes stronger rehearsal restrictions. This implementation supplies session controls and the initial policy interface only. Temporary files can survive exit. Transfer, OS clipboard, speech, optional catalog mechanisms and the complete unreviewed catalog are not certified excluded. A mode notice appears at entry. No continuous pilot marking or verified manifest. Never use as B1.
* The existing ID is used instead of collecting a new symbol. Adult operators must know which ID belongs to which fictional profile. Test comprehension independently. Device approval can fail on focus loss, including secondary report setup prompts. Never share enrolled authenticators.
* The first proposed device remains an unselected dedicated Android tablet. B1 usability, B2 broader interactions, B3 longitudinal learning, C siblings, D institutions and E general release remain unavailable. Neither device approval nor a code establishes legal authorization.
* Numbering conflict recorded without altering WP-00. Its handover calls educational disposition WP-04. Here WP-04 means CI/CD Quality Gates. Independent pedagogical review remains a parallel human workstream. WP-02 covers lifecycle, WP-03 eligibility and build policy, WP-05 incident response, WP-06 device security/privacy, WP-07 accessibility, WP-08 trusted distribution and WP-09 re-audit.

See [verification](verification-report.md), [finding overlay](findings-status.json) and [WP-02 prerequisites](wp-02-handover.md). No later work package initiated.

## File inventory

The following paths are relative to the repository. The seven artifacts in this directory are additional untracked work. The index remains empty of changes.

- Modified  lib/controller/app_controller.dart
- Modified  lib/controller/guardian_controller.dart
- Modified  lib/controller/practice_cursor.dart
- Modified  lib/infrastructure/checkpoints.dart
- Modified  lib/infrastructure/companion_api.dart
- Modified  lib/infrastructure/profile_store.dart
- Modified  lib/infrastructure/report_vault.dart
- Modified  lib/main.dart
- Modified  lib/model/messages_de_at.g.dart
- Modified  lib/model/messages_tr_tr.g.dart
- Modified  lib/view/guardian_page.dart
- Modified  lib/view/home_page.dart
- Modified  lib/view/read_aloud.dart
- Modified  test/accessibility_guidelines_test.dart
- Modified  test/accessibility_test.dart
- Modified  test/companion_api_test.dart
- Modified  test/companion_personalization_test.dart
- Modified  test/dino_test.dart
- Modified  test/discovery_rehearsal_test.dart
- Modified  test/focus_steps_test.dart
- Modified  test/guardian_restart_test.dart
- Modified  test/instruction_workshop_test.dart
- Modified  test/integrated_learning_test.dart
- Modified  test/learning_world_test.dart
- Modified  test/narration_test.dart
- Modified  test/pedagogical_rehearsal_test.dart
- Modified  test/practice_routing_test.dart
- Modified  test/profile_preferences_test.dart
- Modified  test/profile_removal_test.dart
- Modified  test/spelling_notebook_test.dart
- Modified  test/text_display_test.dart
- Modified  test/world_rewards_test.dart
- Modified  tool/linux_atspi_smoke.py
- Added  lib/bootstrap.dart
- Added  lib/l10n/session_de_AT.arb
- Added  lib/l10n/session_tr_TR.arb
- Added  lib/model/session_access.dart
- Added  lib/view/profile_dialog.dart
- Added  test/profile_authority_test.dart
- Added  test/session_access_test.dart
