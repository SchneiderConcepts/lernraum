# WP-00 · Build policy proposal

**HOLD · No policy implemented.** AI-01, PRIV-01–04, SEC-01/02, REL-01/02, CI-01.

## Current seams

`lib/main.dart:50–125` opens shared stores, loads both full catalogs, routes and help, constructs CompanionApi and splits child writer from GuardianController. The panel offers local help before optional strategy selection. Stored api/apiUsage settings can outlive a profile. `lib/infrastructure/knowledge_assets.dart` uses LERNRAUM_KNOWLEDGE_PUBLIC_KEY for signed catalog installation. That key does not authorize lessons.

`.github/workflows/ci.yml` pins Flutter 3.50.3, validates assets and builds five targets. Android release uses debug signing in `android/app/build.gradle.kts`, iOS device builds use --no-codesign. These outputs cannot establish B provenance.

## One entry point and one immutable policy

Propose a single compile-time selector (e.g. `--dart-define=LERNRAUM_MODE=pilot`) resolving to a versioned, reviewed policy at composition before any store opens. Pair pilot mode with a bundled scope manifest from WP-03. Missing selector may default to development only for local debug. Unknown, contradictory, missing release policy or invalid manifest stops before lessons. No preference, import, runtime switch or debug flag may elevate authority. Keep one MVC implementation and existing platform projects.

Mode | Capabilities and identity
---|---
Development | Clearly marked local engineering build, isolated synthetic stores, full test catalog and explicit test adapters, model off by default, no promotion
Rehearsal | Persistent synthetic-only banner, disposable fixture store, local deterministic help, pending material marked for review, test-only in-memory transfers, no external model or catalog update
Pilot | Reserved for independently authorized candidate, visible pilot ID and scope revision, B restrictions below, no mutable overrides
General availability | Reserved and rejected until separate reviewed platform, content, retention, update and distribution policies exist, no inheritance from development

Use existing models and `LearningCompanion`. Inject only permitted services and a scoped task resolver into controllers. Views project available actions. Remove direct restricted adapter access from views and enforce import boundaries. For B use transient state and a no-op observation sink, never instantiate persistent stores. Require separate clean OS sandboxes for tests and pilot, prohibit in-place mode changes. Synthetic input in rehearsal is an operator obligation, arbitrary typed text cannot be certified fictional.

## Future denial tests on the candidate

For each row exercise controller calls without UI, restored state, restart and release-mode navigation. Check effects with spies and physical evidence. A missing button alone fails verification.

Restriction | Enforcement and decisive test
---|---
Model absent in rehearsal and B | Do not construct CompanionApi, settings editor or HTTP adapter. Seed enabled legacy settings and credentials in fixtures, invoke every help goal repeatedly after restart. Assert identical local advice, no usage changes, client construction, loopback or external traffic. No model needed
Reviewed tasks only in B | Resolve exact IDs and dependencies before creation, render, resume, hint and score. Reject stale indices, other grades/locales, routes, generators, fallback catalogs, bridges and recommendations. Traverse all entry points and compare emitted IDs to [scope](pedagogical-review-scope.md)
No external import/export or clipboard in B | Omit Transfer, maintenance, copy and knowledge installation capabilities even with public key supplied. Try valid payloads, old catalog overrides, code copying and direct handlers. Assert no parse, file, clipboard read/write or new profile. Test editable control menus separately. Rehearsal fakes must never reach OS sinks
One adult-started session | Gate creation on fresh device approval. Deny missing auth, cancellation, stale callbacks, second profile, grade changes, enrollment and reset. Verify no child route before approval or after background, timeout or exit
No retained learner state | Reject legacy sandbox before reading learner records. Attempt notebook, open writing, customization, checkpoint, event, report and export writes. Inspect files, process restart, logs and restore for markers. Rehearsal reset must remove fixture state
Restricted assistance | Allow reviewed local tips and accessible text, exclude app speech adapters pending device review. Force speech and fallback paths with missing voices, expect zero synthesis calls or audio files. Test offline OS assistive speech separately
Target and channel | Fail packaging/promotion for other platforms, wrong mode, debug signer, stale policy or unlisted digest. Check OS support at startup and device inventory at controlled installation. Test incompatible OS and rejected handoff to a second device. Physical custody remains essential
Identity and promotion | Show mode/version/scope at entry and about screen. Tamper with manifest, omit checks, request GA, substitute a binary or sign with wrong key. Require startup denial where detectable and independent promotion refusal in every case

Record SHA, version, toolchain, policy and manifest digests, device/OS, signer fingerprint, artifact SHA-256, checks, scanner dispositions, both independent decisions, operator, date, recipient inventory reference and rollback target privately. Bind final decisions to the finished binary outside it to avoid a circular digest. Verify installed identity and rehearse withdrawal before release. A compile-time selector cannot prevent redistribution or authenticate a rebuilt binary.
