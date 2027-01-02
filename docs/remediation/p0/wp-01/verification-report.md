# WP-01 verification • 2027-01-02

Local Linux x86_64. Flutter 3.50.3 user-branch 493b58a7f9, engine 9512202666, Dart 3.14.3, DevTools 2.61.0, Python 3.14.4, Git 2.53.0. Existing SDK, generated plugin metadata and packages. No dependency installation. All exercises used fictional data.

## Results

Check | Outcome
---|---
Initial Flutter run | 456 passed, 0 failed, 0 skipped. Started before edits, finished while work proceeded. Historical baseline also 456
Intermediate full suite | 458 passed, 0 failed, 0 skipped before additional fixtures. LCOV 16,117 / 18,368
Final full Flutter suite | 470 passed, 0 failed, 0 skipped, 68 files, 7m22s
Final LCOV | 16,357 / 18,412 DA entries in 170 reported sources, 88.84%. Historical 15,982 / 18,029 over 167 sources, 88.65%. Increase of 0.19 percentage points with changed scope. No branch or platform coverage claim
Focused authority tests | 14 passed, 0 failed, 0 skipped
Serial regression | 88 passed, 0 failed, 0 skipped in 16 files, including all 14 requested existing families. Subsets overlap the full suite
Format and size | 252 Dart files checked, zero changes. No authored file over 1,000 lines. Diff whitespace clean
Analysis | Exit 0, 146 infos vs historical 148, 0 warnings, 0 errors. 122 deprecated uses and 13 missing braces overall. New notices include GlobalMaterialLocalizations in bootstrap, material import in profile_authority_test and one brace suggestion in session_access. Existing brace suggestions reduced
Python | 6 passed, 0 failures, 0 skips. Native layer and permission checks, messages and local curriculum validation passed. 80 goals, 296 closed and 104 open, independent review pending. Public RIS comparison UNCHANGED for both sources at 13:22 UTC
Linux rehearsal | Release build succeeded in build/linux/x64/release/bundle. lib/libapp.so SHA-256 7f1d51174794540d7768f2adb7ba08a4e0ed11dc6d4a9bee9a63fbff5568a33f. Local artifact only
Linux AT-SPI | Private Xvfb session detected enabled German approval button and no editable, create-profile, ID or math controls. Exit 0. Desktop portal FUSE and PipeWire warnings in the private environment. No OS challenge triggered
Integrity | 17 of 17 SHA-256 entries match. HEAD, index, version, dependency files, curriculum and historical evidence unchanged

## Executed commands

From lernraum, repeated invocations consolidated. Redirections to scratch logs omitted where irrelevant. SDK cache access initially failed read-only, then ran with permission. The first network sandbox attempt could not resolve RIS and the permitted retry succeeded.

```bash
git status -sbuall
git rev-parse HEAD
grep ^version pubspec.yaml
git diff --stat 05d0dfb
sha256sum docs/{audits/p0-baseline,remediation/p0/wp-00}/* >/tmp/wp1.sha
export PATH="$HOME/.cache/lernraum-toolchain/flutter/bin:$HOME/.cache/lernraum-toolchain/linux-tools/usr/bin:$PATH" LD_LIBRARY_PATH="$HOME/.cache/lernraum-toolchain/linux-tools/usr/lib/x86_64-linux-gnu"
flutter --version
flutter test --no-pub -r expanded
python3 -B tool/generate_messages.py
~/.cache/lernraum-toolchain/flutter/bin/cache/dart-sdk/bin/dart format lib test
~/.cache/lernraum-toolchain/flutter/bin/cache/dart-sdk/bin/dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub -r expanded test/session_access_test.dart test/profile_removal_test.dart
flutter test --no-pub -r expanded test/profile_authority_test.dart test/session_access_test.dart
flutter test --no-pub -j 1 -r expanded test/{profile_authority,session_access,guardian_controller,guardian_lifecycle,guardian_recovery,guardian_restart,report_security,profile_removal,spelling_notebook,practice_routing,integrated_learning,accessibility_guidelines,learning_session,curriculum_checkpoint,sol_guardian_transfer,companion_api}_test.dart
flutter test --no-pub --coverage -r expanded
awk -F, '/^SF:/{s++}/^DA:/{n++;if($2>0)h++}END{print s,h,n,h*100/n}' coverage/lcov.info
python3 -B tool/check_native_boundaries.py
python3 -B tool/check_learning_release.py
python3 -B tool/generate_messages.py --check
python3 -B tool/check_curriculum.py --validate-only
python3 -B -m unittest discover -s tool -p 'test_*.py'
python3 -B tool/check_curriculum.py --output /tmp/wp1.ris.json
find lib test -name '*.dart' ! -name '*.g.dart' -exec awk 'FNR>1000{print FILENAME;nextfile}' {} +
flutter build linux --release --no-pub --dart-define=LERNRAUM_MODE=rehearsal
sha256sum build/linux/x64/release/bundle/lib/libapp.so
GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a /usr/bin/python3 tool/linux_atspi_smoke.py --locked-entry
git diff --check
git diff --cached --stat
sha256sum --check docs/remediation/p0/wp-01/historical.sha256
```

Early analysis and focused compilation found four references to now-private directory fields. Fixtures now use their own paths. ARB generation first rejected missing placeholder metadata. The first two intermediate serial runs each had 84 passes and one failure in the new widget test. Fake-clock completers timed out, then the revoked controller was mistaken for a newly issued one. A focused rerun also found a leftover semantics handle. The final test waits on the actual learner ID, uses Flutter's managed semantics and verifies the visible tree. All resolved. No unrelated failing test observed.

Legacy multi-profile tests explicitly use synthetic constructors to exercise their original layer. They do not prove the real gate. Deletion now asserts no selection, a blank report chooser and the intact remaining entry. The gate test uses only an injected debug approval and real temporary stores. It covers denial, keyboard retry, 200% text, duplicate labels, cancellation, confirmation, exit and interrupted dialogs. Controller/storage tests cover invalid attempts, revoked reads, queued writes, actual reloaded notebook, preferences, checkpoints and decrypted event attribution. Policy tests reject pilot, unknown, contradictory, release development and runtime test-adapter misuse. Delayed speech uses an injected Linux voice. Recommendation computation is synchronous. Expired continuation checks are synthetic. Dedicated B1 execution with legacy stores is blocked, not claimed tested.

No full post-authentication AT-SPI run. The old script expects immediate creation and automatic entry. Its original assertions remain, the new locked check is separate. CI and authenticated desktop rehearsal need an explicit mode and a trusted interactive operator path. No adb or configured Android SDK found, no selected physical device. No iOS, macOS or Windows build on this host. Prototype checks not applicable to this native-only diff. No scanner, network interception, fresh dependency resolution, backup, production signing or external assessment.

## Physical verification matrix

All rows **NOT EXECUTED**. Record Android manufacturer/model, OS and patch level, build SHA and digest, signer, authenticator enrollment, test date, reviewer and custody privately before executing. All currently unselected. S = independent security, P = independent privacy, A = accessibility specialists and disabled testers, C = witnessed device custody.

Scenario | Action and acceptance | Witness
---|---|---
Factors and offline approval | Inspect sole adult control, airplane mode, valid factor, wrong factor, cancel, unavailable and shared factor. Only a valid exclusive setup qualifies. Reject shared custody even if OS approves | S C
Lifecycle during prompt | Interrupt, rotate, overlay accessibility service, lock, background twice, return late. No stale admission. Verify secondary enrollment and recovery denial/retry | S A C
Two aliases | Distinct notebook, cursor, preferences and event markers. Switch during submission, handoff and narration. Check focus, history, back stack, recommendations and event counts after reload | S P A
OS lock, home, task switcher | Inspect preview, app switch, resume, timeout and repeated foreground signals. No prior content or automatic access. Compare ordinary in-app pause | S P A C
Termination | Kill while saving and restart. Inspect staged writes and sibling attribution. Require fresh approval. Rehearse withdrawal and recovery with a fictional vault | S P C
Separate OS users | Switch locked accounts, inspect data boundaries, backup, restore and ordinary file access. Reject deployments exposing plaintext to siblings | S P C
Accessible operation | TalkBack, switch, hardware keyboard, large text, high contrast, reduced motion. Check retry, duplicate recognition, cancellation, stop, stale announcements and focus | A P C
External traces | Inspect keyboard history, clipboard, speech temp, OS logs, network and snapshots with synthetic markers. Require independent retention decision | S P C

## Acceptance disposition

AC-01–03 and AC-05–07 implemented and automatically exercised. AC-04, AC-08–10 and AC-12 implemented at application scope, with automated synthetic evidence only. AC-11 existing encrypted vault regressions passed. AC-13–14 compiled policy resolution and refusal tested, no B1 runtime. AC-15 verified only for tested widgets and locked Linux entry. AC-16 Flutter/Python regression passed, post-auth native smoke pending. AC-17 through AC-20 evidenced by checksums, matrix, handover and Git inspection. Independent verification unavailable throughout. No unconditional completion.
