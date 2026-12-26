import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/help_translations.dart';

Future<void> loadOfflineHelp() async {
  try {
    final raw = await rootBundle.loadString('assets/help/tr_TR.json');
    HelpTranslations.loadTurkish(jsonDecode(raw));
  } on FlutterError {
    HelpTranslations.loadTurkish(null);
  } on FormatException {
    HelpTranslations.loadTurkish(null);
  }
}
