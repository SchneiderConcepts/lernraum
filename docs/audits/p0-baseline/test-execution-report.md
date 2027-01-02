# I • Execution and CI evidence

2027-01-02 UTC, 05d0dfba736e639733e5415b7199e5aef865ce74, Ubuntu 26.04.1 LTS x86_64, Bash, Git 2.53.0, Python 3.14.4, Flutter 3.50.3 framework 493b58a7f9 (local user-branch channel), Dart 3.14.3, Node 24.24.0, npm 11.21.3. Existing local SDK, package cache, generated metadata, Node modules and Chromium cache reused. No install or dependency resolution requested. Results do not establish clean-machine reproducibility. Repository scripts inspected for side effects, fixtures and network behavior before execution. Test data synthetic.

## Commands and outcomes

From repository root, exact effective commands below. Each Python check exited zero. Existing untracked build and coverage files were excluded from evidence.

```bash
python3 -B tool/check_native_boundaries.py
python3 -B tool/check_learning_release.py
python3 -B tool/generate_messages.py --check
python3 -B tool/check_curriculum.py --validate-only
python3 -B -m unittest discover -s tool -p 'test_*.py'
python3 -B tool/check_curriculum.py
find lib test -name '*.dart' ! -name '*.g.dart' -exec awk 'FNR>1000{print FILENAME;nextfile}' {} +
```

Layer and permissions, generated messages and local baseline valid. No over-limit Dart path printed. Six Python tests passed including mock RIS changes and errors, revision handling, blind export preservation and broken references. Release inventory reported 80 goals, 296 closed, 104 open, independent review pending. Read-only live RIS comparison at 07:10 UTC returned UNCHANGED for both documents. No historical base comparison in local invocation. Asset counts in the report used inventory() grouped by ID and CLOSED membership and Python JSON array counts by grade, ID and review.

Equivalent setup with temporary variable names normalized. Output redirection to scratch logs omitted where immaterial. The temporary directory was created outside Git.

```bash
D=$(mktemp -d)
git archive HEAD | tar -x -C "$D"
mkdir "$D/.dart_tool"
cp .dart_tool/package*.json "$D/.dart_tool"
cp -r prototype/node_modules "$D/prototype/"
cd "$D"
export PATH="$HOME/.cache/lernraum-toolchain/flutter/bin:$PATH" FLUTTER_SUPPRESS_ANALYTICS=true CI=true
flutter --version
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --coverage -r expanded
```

- 247 files formatted in check mode, zero changes. Analysis exit 0 with 148 informational items including 120 deprecated member uses and 17 missing brace suggestions. No warnings or errors reported. CI permits infos.
- Flutter exit 0, **456 passed** in 8m59s. 66 test files in scope. LCOV DA entries with hits divided by all DA entries = 15,982 / 18,029 (88.65%) across 167 reported sources. No branch or full-repository percentage implied. No threshold found. Concurrent expanded output repeats active test titles. A serial subset below provides focused attribution.
- Unit and widget families include report security, guardian lifecycle and recovery, transfer, profile preferences/removal, curriculum, knowledge signatures, mastery, recommendations, sessions, rewards, workshop fixtures, story, spelling, discovery, language and number paths, display, narration and companion API. integrated_learning_test.dart and pedagogical_rehearsal_test.dart exercise combined application behavior. discovery_rehearsal_test.dart logged 108 area measurements over 12 fictional runs. No tracked native integration_test/ device suite found despite declared SDK dependency.

In a separate shell in the scratch prototype directory, each command inherited LEARNING_BROWSER_BUILD=1.

```bash
cd "$D/prototype"
npm -v
for cmd in 'npm run format:check' 'npm run lint' 'npm run typecheck' 'npm run check' 'npm run build' 'npm test' 'npm run test:browser'; do
  LEARNING_BROWSER_BUILD=1 $cmd
done
```

All exit 0. Check verified 44 files and 83 development licenses. TypeScript scope is only src/model/number-board.js per tsconfig.json. Build writes scratch dist and syntax checks JS. **38 Node and 18 Chromium tests passed**, no skips. Tests cover storage, number and language rules, offline reload, cross-tab deletion, alternative orders, keyboard, reduced motion and selected axe checks. browser.support.mjs:54–79 observes external page requests. This does not measure native or website traffic.

Linux and focused tests from scratch root. For the copy line, run from the original checkout after the first build attempt.

```bash
T=$HOME/.cache/lernraum-toolchain
export PATH="$T/flutter/bin:$T/linux-tools/usr/bin:$PATH" LD_LIBRARY_PATH="$T/linux-tools/usr/lib/x86_64-linux-gnu" FLUTTER_SUPPRESS_ANALYTICS=true CI=true
flutter build linux --release --no-pub
# Original checkout
cp .flutter-plugins-dependencies "$D/"
cd "$D"
flutter build linux --release --no-pub
GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a /usr/bin/python3 tool/linux_atspi_smoke.py
GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a /usr/bin/python3 tool/linux_atspi_smoke.py
flutter test --no-pub -j 1 -r expanded test/{guardian_controller,guardian_lifecycle,guardian_recovery,guardian_restart,report_security,profile_removal,companion_api,accessibility_guidelines}_test.dart
```

First build failed because scratch lacked generated JNI plugin linkage. Reusing the existing metadata fixed the build. No project edits. Both smoke runs found the app in Orca, created a temporary profile through AT-SPI and found read, check and pause controls. Explicit repeat exit 0. Private desktop portal, PipeWire and bus shutdown diagnostics appeared. This does not verify audible narration or independent screen reader use. Serial **42 passed** in 22s, repeated subset excluded from totals.

```bash
export PUB_HOSTED_URL=https://pub.dev
dart pub deps --json >graph.json
flutter --version --machine >sdk.json
python3 -B tool/pub_sbom.py graph.json sdk.json >dart.cdx.json
cd prototype
npm sbom --offline --sbom-format cyclonedx >../npm.cdx.json
```

Generated parseable CycloneDX output with 70 Dart and 83 npm component entries. No schema certification, native binary reconciliation or CVE conclusion. No scratch artifacts committed.

## Workflow verification

- .github/workflows/ci.yml:1–210 on push, PR and dispatch runs quality, five platform builds, dependencies and curriculum. Daily 05:37 UTC schedule omits quality and builds, compares RIS live. PR/push checks validate baseline with previous version when available. Builds run independently of quality. Format, size, native boundaries, release inventory, localization, analysis and tests are failing steps on nonzero exits. Coverage upload retained 30 days. Linux includes AT-SPI, Android testing APK uses debug signing, Windows uses Inno Setup, macOS DMG, iOS unsigned device and debug simulator. Build outputs retained 14 days.
- Dart SBOM retained 30 days, checksum-verified OSV-Scanner 2.7.1 on pubspec.lock and Gitleaks 8.30.1 on checkout. Native dependency checkout uses default depth. .github/workflows/prototype.yml:1–79 runs Node checks, build and Chromium except scheduled, plus npm audit threshold moderate, full-history Gitleaks and npm SBOM retained 14 days. Weekly Monday 05:31 UTC supply chain. Both workflows declare contents read, pinned action commits and disabled checkout credential persistence. OS packages, runners and bootstrap sources remain trust dependencies.
- GitHub Actions connector queried exact SHA. [Native push](https://github.com/SchneiderConcepts/lernraum/actions/runs/52491740149) reported all eight jobs successful, [prototype push](https://github.com/SchneiderConcepts/lernraum/actions/runs/52491740142) both successful. [Native PR](https://github.com/SchneiderConcepts/lernraum/actions/runs/52491782486) and [prototype PR](https://github.com/SchneiderConcepts/lernraum/actions/runs/52491782522) also reported success. Push artifact metadata listed five platform bundles, coverage and two SBOMs with digests. No artifact download, independent verification, raw scanner review or signed provenance established.
- Public API GETs for [main](https://api.github.com/repos/SchneiderConcepts/lernraum/branches/main) and [audited branch](https://api.github.com/repos/SchneiderConcepts/lernraum/branches/codex%2Flernwelten-faecherpfad) returned protected false. [Rulesets](https://api.github.com/repos/SchneiderConcepts/lernraum/rulesets) returned an empty list. No verified mandatory merge or distribution barrier. Private settings, bypass rights, organization controls, Dependabot alerts, security scanning and actual deployment controls unavailable. No tracked Dependabot update configuration, dedicated SAST, mobile assessor, web DAST, Scorecard or attestation job found. Prioritize existing scan triage, targeted static checks and native SBOM reconciliation before adding tools.

## Boundaries

Read-only HTTPS checks used curl -qsS --max-time 10 against the public root, datenschutz.html, kontakt.html and buch.js. Privacy page, contact page and JS text matched local static counterparts at inspection. No backend, authenticated service, contact submission, active scanning or continuous network capture. Public RIS endpoints only for curriculum. No personal inputs supplied.

Not run locally: clean install and fresh lock resolution (prohibited installation), npm audit and CI scanner downloads, repository-history scanning, store signing, packaging and non-Linux builds, actual device integration, backup, synchronized clipboard, real model, live speech quality, penetration testing, independent content review and child studies. osv-scanner, gitleaks, semgrep, syft, zaproxy, mobsf and scorecard were not on PATH. No additional tools installed. Historical CI success is a point-in-time signal. No assertion about current CVEs, clinical outcomes, legal compliance or unrestricted release.
