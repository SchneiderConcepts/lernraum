import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/report_vault.dart';

void main() {
  test('locking also invalidates an unlock in progress', () async {
    final directory = await Directory.systemTemp.createTemp(
      'lernraum-session-',
    );
    try {
      final vault = ReportVault(directory);
      final code = vault.generateAccessCode();
      await vault.enroll(code);
      final controller = GuardianController(vault);

      final opening = controller.unlock(code);
      final denied = expectLater(opening, throwsA(isA<VaultAccessException>()));
      controller.lock();
      await denied;
      expect(controller.isUnlocked, isFalse);
      expect(
        () => controller.readFor('any-profile'),
        throwsA(isA<VaultAccessException>()),
      );
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
