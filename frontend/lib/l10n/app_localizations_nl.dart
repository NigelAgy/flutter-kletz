// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get profileTitle => 'Dit is het startscherm';

  @override
  String scoreText(Object score) {
    return '$score Punten';
  }

  @override
  String get resetButton => 'Score resetten';

  @override
  String get profileTab => 'Home';

  @override
  String get challengesTab => 'Uitdagingen';

  @override
  String get otherUsersTab => 'Andere gebruikers';
}
