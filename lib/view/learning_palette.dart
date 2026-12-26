import 'package:flutter/material.dart';

import '../model/profile_preferences.dart';

extension LearningPalette on PreferencePalette {
  Color get seed => switch (this) {
    PreferencePalette.forest => const Color(0xff146d59),
    PreferencePalette.slateBlue => const Color(0xff4b6685),
    PreferencePalette.sand => const Color(0xff806246),
    PreferencePalette.lavender => const Color(0xff716486),
  };
}
