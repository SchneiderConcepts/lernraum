import 'dart:io';

import 'package:local_auth/local_auth.dart';

final class DeviceApproval {
  static Future<bool> request(String reason) async {
    try {
      if (Platform.isLinux) {
        final result = await Process.run(
          '/usr/bin/pkexec',
          ['--disable-internal-agent', '/usr/bin/true'],
          includeParentEnvironment: false,
          environment: {
            for (final name in [
              'DISPLAY',
              'WAYLAND_DISPLAY',
              'XDG_RUNTIME_DIR',
              'DBUS_SESSION_BUS_ADDRESS',
              'LANG',
            ])
              name: ?Platform.environment[name],
          },
        );
        return result.exitCode == 0;
      }
      return await LocalAuthentication().authenticate(localizedReason: reason);
    } on Exception {
      return false;
    }
  }
}
