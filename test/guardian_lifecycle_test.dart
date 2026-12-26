import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/view/guardian_page.dart';

void main() {
  late GuardianController guardian;
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('guardian-lifecycle');
    final vault = ReportVault(directory);
    final code = vault.generateAccessCode();
    await vault.enroll(code);
    guardian = GuardianController(vault);
    await guardian.unlock(code);
  });
  tearDown(() async {
    guardian.lock();
    await directory.delete(recursive: true);
  });

  Future<void> start(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.linux,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        home: GuardianPage(
          controller: guardian,
          profiles: const [],
          competencies: const {},
          labels: const {},
          rules: const ProgressRules(),
          create: (_, _, _) async {},
          onHistory: (_, _) {},
          onEnrolled: () {},
        ),
      ),
    );
    expect(find.text(AppText.lock), findsOneWidget);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    if (tester.binding.lifecycleState == AppLifecycleState.hidden) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    }
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    debugDefaultTargetPlatformOverride = null;
  }

  testWidgets(
    'Desktop briefly covers and then restores the report, hiding locks immediately',
    (tester) async {
      await start(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(seconds: 6));
      expect(find.text(AppText.lock), findsNothing);
      expect(guardian.isUnlocked, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 31));
      expect(find.text(AppText.lock), findsOneWidget);
      expect(guardian.isUnlocked, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      expect(guardian.isUnlocked, isFalse);
      await finish(tester);
    },
  );

  testWidgets('Desktop locks after sustained focus loss', (tester) async {
    await start(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 30));
    expect(guardian.isUnlocked, isFalse);
    await finish(tester);
  });

  testWidgets('Activity extends the idle timeout but idle reports still lock', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(seconds: 170));
    await tester.tap(find.text(AppText.noProfile));
    await tester.pump(const Duration(seconds: 20));
    expect(guardian.isUnlocked, isTrue);
    await tester.pump(const Duration(seconds: 161));
    expect(guardian.isUnlocked, isFalse);
    await finish(tester);
  });

  testWidgets('Mobile inactive state immediately locks the report', (
    tester,
  ) async {
    await start(tester, platform: TargetPlatform.android);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(guardian.isUnlocked, isFalse);
    await finish(tester);
  });
}
