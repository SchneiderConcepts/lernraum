# WP-00 · Implementation handover

**HOLD · Decision foundation only · 2027-01-02.** No finding closed. No WP-01 start authorized by this document.

Branch `codex/lernwelten-faecherpfad`, HEAD `05d0dfba736e639733e5415b7199e5aef865ce74`, pubspec.yaml `0.9.4+17`. HEAD, index and tracked working files matched the audited reference at inspection. Nine pre-existing untracked files in [p0-baseline](../../../audits/p0-baseline/executive-summary.md) are local evidence outside that commit. Preserve them independently. This is a targeted source comparison, no rerun of the audit.

## Decisions awaiting maintainers

Decision | Proposed default | Alternative or escalation
---|---|---
[Purpose and custody](pilot-scope-decision.md) | Continue A only, prepare B usability session on one guardian-controlled Android tablet, no study records | Stay at A if no qualified device, choose another target only with fresh evidence
[Build and delivery](pilot-configuration-proposal.md) | One immutable selector, pilot manifest, deterministic tips, controlled private signed installation | Defer if signing, independent verification or custody unavailable. Reopen review for AI, transfers or other platforms
[Profile access](profile-isolation-decision.md) | Adult-approved transient entry for B, retain sibling design with OS separation and scoped grants | Specialist-reviewed storage before exposure to same-account file access
[Data](data-lifecycle-decision.md) | Discard on interruption/exit, no reports, notebook or exports | Longitudinal mode only with approved retention, recovery, archive and backup plan
[Learning](pedagogical-review-scope.md) | Four grade 2 de-AT closed tasks with accessible local support | Narrow further on review failure, expand only through renewed dependency review
[Operations](incident-response-proposal.md) | Approve primary and backup, secure channel, private evidence custodian, independent gate owners | Obtain external coverage or suspend use

Obtain [external decisions](external-review-checklists.md) on authority, lawful basis, DPIA, participant protection, product and rights scope, school/ethics applicability, review independence and incident escalation. Record decisions privately by scope and date. Rehearse withdrawal and response before child use.

## Implementation contract

These WP labels split the [baseline backlog](../../../audits/p0-baseline/remediation-backlog.md) into implementation steps. All tests below are future requirements with synthetic fixtures. Hardware means the actual proposed device, OS revision and candidate, plus every additional environment claimed.

### WP-01 · Session and profile authority

- **Needs** approved custody, adult factors, lock triggers, migration and recovery policy. Define shared policy interface before wiring controllers. PRIV-01, SEC-01, LEG-01.
- **Accept** only a fresh authorized grant can start or switch. B cannot load persistent profiles. No automatic fallback, cross-ID reads, writes or lingering semantics. Preserve sibling data and keep guardian capabilities out of lessons.
- **Regress** guardian_controller, guardian_lifecycle, guardian_recovery, guardian_restart, spelling_notebook and profile_removal tests. Add duplicate aliases, old grade areas, stale callbacks, delete-selected, migration interruption and direct unauthorized reads.
- **Witness** independent security and accessibility reviewers exercise offline provisioning, denied/cancelled or shared factors, background, task switcher, timeout, relaunch, separate OS users and recovery. Reject unsupported custody.

### WP-02 · Retention and disposal

- **Needs** WP-01 grants and write barriers, authorized deletion scope, archive exceptions and restore rules. PRIV-02–04, SEC-01/02, LEG-01.
- **Accept** B leaves no learner records or app clipboard copies. Persistent paths distinguish current clearing, profile removal and archive disposal, resume interrupted operations and preserve other learners. Every external copy has a documented boundary. No silent restore or false success.
- **Regress** report_security, profile_removal, practice_routing, curriculum_checkpoint and sol_guardian_transfer tests. Add v1 and multiple generations, failed writes, orphan files, old codes, withdrawal, restore and disabled import. Before accepting imports require valid legacy round-trip and inconsistent histories rejected atomically.
- **Witness** independent privacy and network reviewers trace markers through crash, reinstall, device migration, backup/sync, paste history, keyboard, logs, network and denied OS services. Require no unexplained destinations or sensitive diagnostics.

### WP-03 · Policy and educational promotion controls

- **Needs** frozen B scope, build identity and reviewer schema. Inventory work may parallel WP-01/02. Final candidate integrates both. AI-01, REL-01/02, CI-01, PED-04.
- **Accept** exact runtime and reviewed ID sets match. Fail closed on missing policy, wrong target, unexpected reachable items, stale hashes or failed checks. Local tips work offline without model calls. Changed hints invalidate affected decisions, generator changes reopen families and unrelated packaging edits preserve educational approvals.
- **Regress** tool/test_learning_release.py, tool/test_check_curriculum.py, companion_api, curriculum_content and knowledge_catalog tests plus every [denial case](pilot-configuration-proposal.md#future-denial-tests-on-the-candidate). Include reordered IDs, pending fixtures and a controlled failing promotion check.
- **Witness** editor verifies dependency invalidation. Second operator verifies installed digest, signer, negative promotion, mismatch refusal and rollback. Independent network reviewer observes restart with stale model settings and zero model traffic on hardware.

### WP-04 · Independent educational disposition

- **Needs** frozen units and independent reviewers. Blind solving can start early. Final binding requires WP-03 manifest and integrated WP-01/02 candidate. PED-01–03, A11Y-01, AI-01, REL-01.
- **Accept** dated objective mapping and second-pass comparison for every task, variant, support and feedback dependency. Resolve discrepancies or exclude and prove denial. No unsupported progress interpretation, blocking access barrier or forced participation.
- **Regress** curriculum_visual, curriculum_evidence, mastery, report_overview, accessibility_guidelines and focus_steps tests. Include all card permutations, alternative numeric forms, distractors, hints, retries, delayed transfer and report exclusion.
- **Witness** independent teachers, language, inclusion and psychology specialists review meaning. Disabled testers and AT specialist complete physical start, tasks, pause, help, incorrect entry, recovery and stop with TalkBack, switch or keyboard, large text and offline operation. Record criterion and retest per barrier.

## Remaining release boundary

All 21 [registered findings](../../../audits/p0-baseline/findings-register.json) remain unresolved. Primary LEG-01, AI-01 and SEC-03 remain open alongside LEG-02, PRIV-01–04, SEC-01/02/04, PED-01–04, A11Y-01, CI-01/02, REL-01/02 and ARCH-01. Track site and processor evidence before pilot contact, scanner coverage and native inventories before delivery, and adapter boundaries during integration.

WP completion alone cannot authorize release. Require separate independent security/privacy and pedagogical decisions on the same SHA, scope and artifact digest under the [baseline gates](../../../audits/p0-baseline/quality-gate-assessment.md), plus applicable legal and institutional decisions, witnessed incident rehearsal and trusted delivery. Any missing applicable evidence keeps HOLD.
