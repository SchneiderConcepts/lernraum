# WP-00 · Pilot scope decision

**HOLD · 2027-01-02 · Pending maintainer decision.** Only A fits the [baseline recommendation](../../../audits/p0-baseline/executive-summary.md). Prepare B for a short usability and comprehension session. No recruitment, study authorization, efficacy claim or child use follows from this proposal.

## Custody and entry matrix

Case | Users and device owner | OS account owner | Supervision and authority | Isolation prerequisite
---|---|---|---|---
A | Adult testers, team test device | Tester, disposable account | Controlled scripted rehearsal, no child or guardian authorization | Fictional fixtures only, isolated from family data
B | One grade 2 learner, guardian-owned dedicated Android tablet | Guardian controls sole account and all authenticators | Guardian authorizes each start, stays present and ends session, child can decline or stop | Clean install, single transient identity, no profile chooser or previous data
C | Siblings on family tablet | Guardian manages separate OS users where supported | Adult verifies learner at every handoff, permission and assent per child | Separate users preferred, otherwise scoped guardian grant with tested relock and storage protection
D | Pupils on institution-owned pool | Institution provisions isolated managed accounts | Staff supervise handoffs under documented delegation, school authority and family permissions determined independently | No generic shared login, per-learner container, wipe and verify before reassignment
E | Individual or sibling users, private or loan devices | Individual or shared, custody uncertain | No live supervisor, authorization, withdrawal and safeguarding must work remotely or offline | Independent accessible authentication, recovery and protected per-user storage, including on shared accounts

## Data and delivery matrix

Case | Data and disposal proposal | Backup and clipboard exposure | Accessible routes to verify | Distribution and technical limits
---|---|---|---|---
A | Invented profiles, notes, reports and codes, clear sandbox after run | Isolate sync, exercise copies with markers only | Keyboard, large text, screen reader and lock smoke tests | Internal identified rehearsal artifact, offline fixtures
B | Fixed alias, grade, answers, hints and display choices in memory, discard on exit, interruption or withdrawal | No app copy or transfer, disable sync, test restore, keyboard and task previews | TalkBack, switch input, scaling, pause, help, denial and exit with guardian | One recorded device/OS combination, privately installed verified signed candidate, four allowlisted tasks
C | Per-child preferences, drafts, optional reports, saved prose off by default, selective deletion including history at withdrawal/end | Verify user-specific restore, prohibit code sync and cross-user clipboard | Accessible private chooser, error recovery, sibling handoff and all B routes | Controlled family channel, approved account matrix, validated migration
D | Minimal coded rosters and work, no personal notes, school governs separate study records and end-of-use purge | Audit management snapshots, roaming, logs and paste policies | Assistive peripherals, classroom privacy, staff recovery and independent stop | Managed signed rollout, tested removal and rollback across fleet
E | Potential long-lived text, reports and copies, require self-service deletion and approved expiry by purpose | Unmanaged restores, sync and clipboard require safe defaults and warnings | Unassisted onboarding, recovery, consent, support and deletion | Defer until supported channel, updates, rollback and unattended safeguards verified

## Independent decisions and residual risk

Core open set for child use = LEG-01, LEG-02, AI-01, SEC-01, SEC-03, PRIV-01–04, PED-01–03, A11Y-01, CI-01, REL-01–02. Require Austrian privacy and product counsel, independent subject, inclusion, security and accessibility reviews and second-operator delivery verification. For all cases add SEC-02 before accepting transfers, SEC-04 before using site operations and CI-02 for component coverage. ARCH-01 and PED-04 remain open across the project. Exclusions need evidence.

Case | Review emphasis and unresolved scope | Remaining risk
---|---|---
A | SEC-03, AI-01, PRIV-03/04, CI-01 and REL-02 for containment and identity, peer check fixtures, counsel before external distribution or real participant records | Accidental real input or confusion with approved build
B | Core, verify absence of persistence and reports, ethics determination before observation | Shoulder surfing, OS traces, adult credential sharing, loss of progress on interruption
C | Core plus independent sibling isolation and historical disposal witness | Unlocked handoff, common OS file access and mistaken recovery
D | Core plus school, ethics, IT and managed-device assessment | Staff overreach, reassigned devices, central backups
E | Core plus independent safeguarding, recovery and broader channel assessment | Coercion, unattended disclosure, unsupported devices

B limits a two-person team's review to one installation procedure and a small lesson set. Android is a proposal based on existing APK tooling and explicit backup rules. Hardware availability, effective exclusions and trusted signing remain unverified. If custody, accessibility or verification fails, stay at A. Preserve C through [WP-01](profile-isolation-decision.md). Reopen both [gates](../../../audits/p0-baseline/quality-gate-assessment.md) for any expansion.
