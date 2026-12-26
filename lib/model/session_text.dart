import 'messages.dart';

abstract final class SessionText {
  static String get title => Messages.text('SessionText_title');
  static String get description => Messages.text('SessionText_description');
  static String get ready => Messages.text('SessionText_ready');
  static String get resume => Messages.text('SessionText_resume');
  static String get home => Messages.text('SessionText_home');
}
