// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get profileTitle => 'This should be the Profile page';

  @override
  String scoreText(Object score) {
    return '$score Points';
  }

  @override
  String get resetButton => 'Reset Score';

  @override
  String get profileTab => 'Profile';

  @override
  String get challengesTab => 'Challenges';

  @override
  String get otherUsersTab => 'Find Other Users';
}
