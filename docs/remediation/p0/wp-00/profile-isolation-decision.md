# WP-00 · Profile protection for WP-01

**HOLD · Recommendation pending maintainer approval.** PRIV-01/03, SEC-01, LEG-01. See the [baseline threats](../../../audits/p0-baseline/threat-model-assessment.md).

## Current boundary

`lib/controller/app_controller.dart:28,102–132,283–360` initially selects the first profile, checks membership on selection, selects newly created profiles and may fall back to the first after deletion. Notebook reads use profile ID. `lib/infrastructure/checkpoints.dart` scopes both workspace files by profile/area. The OS account can read those JSON files. An ID routes data without proving authority.

`GuardianController` uses DeviceApproval for setup and new-report initiation, a vault code for unlock and an active session for maintenance. `guardian_page.dart` handles adult lifecycle locks. None of these establishes who selected a learner. A shared unlock method can approve the wrong person. Preserve the existing encrypted vault, adult-only reads and child writer boundary.

## Options for offline households

Option | Ordinary sibling / accidental access | Saved text and OS trust | Child access, guardian effort and recovery | Migration, vault fit and effort
---|---|---|---|---
Dedicated OS users | Strong with locked switching, wrong unlocked session still possible | Separates files under OS permissions, trusts admin and backups | Familiar accessible OS login where supported, adult provisions and recovers accounts, verify offline unlock | Split mixed data only after verified mapping, separate vault per account complicates family overview. Medium to high
Guardian-approved switching | Blocks ordinary in-app switching and auto-selection if every path checks grant | Plain JSON still readable to file users | No child secret, adult needed each handoff, offline device approval with adult-only factors, fail closed on loss | Keep IDs and vault, require adult binding of old profiles. Medium
Individual profile credentials | Distinguishes learners if secrets remain private, guessing and observation risks | UI credential alone leaves files exposed | Reading, memory and motor burden, accessible retries and adult offline reset needed | Enroll each existing ID, separate from report code. Medium to high
Protected storage per profile | Protects closed files if keys are isolated, cannot pick the right child by itself | Covers notes only if also covering drafts, caches and backups, trusts unlocked process and OS | Transparent after unlock, independent offline key recovery or documented loss | Verified conversion, interruption recovery and specialist assessment alongside existing vault. High
Combined OS separation and guardian grant | Strongest practical handoff where separate accounts exist | OS boundary plus no persistent text by default, assess protected storage before same-account text | Accessible adult handoff, two recovery procedures, no child password | Retain scoped controller and vault APIs, validate each account independently. Medium to high

## Proposed decision

1. B uses one clean dedicated environment, no stored profile, guardian-only device factors and fresh approval per session. Explain loss of progress before start. Do not equate device authentication with legal permission. If adult exclusivity or offline approval cannot be established, deny entry.
2. Keep multiple stable learner IDs for C. Prefer OS separation. Within a trusted account let an authorized guardian select a distinguishable profile privately and issue a short-lived in-memory grant bound to ID, operation and session revision. Show no other names or previews to the child. Require confirmation for duplicate aliases using adult-chosen non-identifying symbols with text equivalents. Deny automatic selection on create, deletion, restart and restore.
3. Validate grant at controller and storage boundaries for reads, writes, observation attribution and queued completions. Revoke on switch, exit, background, timeout or adult lock applicable to the operation. End adult vault access before child entry. Clear views, accessibility labels, narration, drafts and pending callbacks before another grant. Never leave a report session open to maintain a child grant.
4. Where siblings can browse common files, reject that deployment until independently reviewed profile-specific protection covers all sensitive stores or use separate OS accounts. Keep saved notebook entry disabled in restricted modes. No new cryptography or child secrets proposed.
5. On legacy upgrade quarantine mixed stores from child routes. Adult confirms ID mapping and account custody offline. Preserve IDs, grades, preferences, notes and journal linkage. Verify counts and attribution before switching, retry interrupted migrations without duplication and preserve recoverable originals under WP-02 controls. Unknown owner, missing factor or corrupt state keeps data locked. Existing vault recovery applies only to vault access. Require approved adult reprovisioning or a separate clean environment after account loss.

Test two same-name fictional profiles across devices/accounts, stale routes, chooser cancellation, wrong factors, unlock loss, interrupted migration, queued saves, delete-selected and concurrent handoff. Require zero unauthorized display, read, overwrite or event attribution. Test accessible denial and safe retry with independent security and assistive technology reviewers. No collection of age, gender, diagnoses or identity documents.
