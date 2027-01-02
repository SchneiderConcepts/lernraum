# J • Independent release decisions

Scope is a broader native child-facing pilot with the reachable lessons, on each intended platform. Assume no optional model unless separately enabled. Prototype restricted to fictional examples. FAIL denotes a specific deficiency. NOT VERIFIED denotes insufficient evidence. EXTERNAL REVIEW REQUIRED reserves a decision for qualified reviewers. PASS is limited to the exact check named. A single unresolved applicable blocker prevents a positive decision.

## Security and privacy — FAIL

Criterion | Status | Basis and closure
---|---|---
Observed flows documented | PASS | [Inventory](data-flow-inventory.md) covers observed stores, actors and outward paths. Validate deployment separately
Threat model accepted for pilot | NOT VERIFIED | [STRIDE](threat-model-assessment.md) needs device and operator decisions
Dependency and secret checks defined | PASS | Both workflow files include scanners and SBOM jobs
Vulnerability handling through closure | NOT VERIFIED | SEC-03, CI-02. Require current results, owners and incident rehearsal
Shared-device isolation | FAIL | PRIV-01. Same workspace has no independent learner authentication. Restrict scope or provide isolation
Current selective removal logic | PASS | test/profile_removal_test.dart:139–209 covers selection and failure
Whole-lifecycle erasure | FAIL | PRIV-02. Earlier generations separate from active deletion
Adult authorization on hardware | NOT VERIFIED | SEC-01. Verify actual approval and recovery
Network, logs and offline use | NOT VERIFIED | PRIV-04. Native runtime observations missing
Backup, migration and clipboard | NOT VERIFIED | PRIV-03. Require restore and sync evidence
AI output confinement in tested client | PASS | test/companion_api_test.dart and fixed Strategy selection
Optional model deployment safety | NOT VERIFIED | AI-01. Keep disabled or supply runtime review
Trusted build and enforced checks | FAIL | CI-01, REL-02. Test artifacts and unprotected branches do not establish promotion controls
Independent security assessment | EXTERNAL REVIEW REQUIRED | SEC-01/02, include relevant desktop and mobile surfaces
Pilot legal basis, DPIA and channel | EXTERNAL REVIEW REQUIRED | LEG-01/02, SEC-03. Decide applicable duties before processing or distribution
Website operations | NOT VERIFIED | SEC-04. Resolve before using contact for pilot operations

## Pedagogical quality — FAIL

Criterion | Status | Basis and closure
---|---|---
Source drift and core task structure | PASS | Both RIS comparisons unchanged and 400 entries validated
Curriculum interpretation | EXTERNAL REVIEW REQUIRED | PED-01. Review grade-level mappings and omissions
Static content approval | FAIL | PED-02, REL-01. Pending catalog and provisional tasks remain reachable
Generator and variant validity | NOT VERIFIED | PED-02. Selected deterministic checks do not cover every family, context and accepted answer
Progression and adaptive assessment | EXTERNAL REVIEW REQUIRED | PED-03. Verify delayed learning and interpretations with specialists
Target group suitability | EXTERNAL REVIEW REQUIRED | PED-03, A11Y-01. Include attention, literacy and numeracy needs
Motivation and rewards | NOT VERIFIED | PED-03. Test pressure, breaks and quiet paths
Adult reports and child feedback | EXTERNAL REVIEW REQUIRED | PED-03. Verify understanding, attribution and absence of diagnostic inference
Runtime model-authored tasks | NOT APPLICABLE | No such route identified. Reopen on any generation change
Model-selected strategies | NOT VERIFIED | AI-01. Restrict to deterministic tips until strategy suitability reviewed
Accessibility and equivalent tasks | NOT VERIFIED | A11Y-01. Hardware and human evidence missing
Independent educational approval | EXTERNAL REVIEW REQUIRED | docs/erprobung/README.md:31–43, PED-01–03
Prevent shipping unapproved changes | FAIL | REL-01. No comprehensive release check of affected content

## Proposed decision record

Use one candidate SHA, artifact digest and scope with two separate decisions and reviewer roles. Record confidential evidence by opaque reference. Exclude an item only if demonstrably unreachable in that build. A maintainer can coordinate both reviews but cannot substitute a technical check for either independent decision.

Map stable IDs to objectives, source version, prompts, visuals, keys, accepted variants, locale, accessibility alternatives, generator parameters, scoring and report rules. Hash those inputs and trace dependencies. Revalidate changed items and downstream decisions, sample unchanged neighbors and record rationale. A new hint reopens that task and its assisted scoring. A generator change reopens its family. A layout change needs affected accessibility and meaning checks. A build-only change reruns technical checks and provenance without automatically reopening unchanged educational approvals. Unknown dependencies require broader review. Require negative fixtures for missing, stale and provisional records.
