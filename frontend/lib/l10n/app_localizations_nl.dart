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

  @override
  String get dailyChallengeTitle => 'Dagelijkse Uitdaging';

  @override
  String get greatJob => '🎉 Goed gedaan vandaag!';

  @override
  String expiresIn(String time) {
    return 'Verloopt in $time';
  }

  @override
  String get challengeCompleted => 'Uitdaging Voltooid';

  @override
  String get markAsDone => 'Markeer als Klaar';

  @override
  String get weeklyGoals => 'Wekelijkse Doelen';

  @override
  String get allGoalsCompleted => 'Alle doelen bereikt! 🎉';

  @override
  String weeklyGoalProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voltooi nog $count doelen deze week',
      one: 'Voltooi nog 1 doel deze week',
    );
    return '$_temp0';
  }

  @override
  String get noDailyChallenge => 'Geen dagelijkse uitdaging beschikbaar';

  @override
  String get noPersonalChallenges =>
      'Geen persoonlijke uitdagingen beschikbaar';

  @override
  String get extraChallenges => 'Extra Uitdagingen';

  @override
  String get maybeLater => 'Misschien later';

  @override
  String pointsEarned(int points) {
    return 'Uitdaging voltooid! +$points punten';
  }

  @override
  String get completed => 'Voltooid';

  @override
  String get averageHeader => 'GEMIDDELDE';

  @override
  String averageChallenges(int average) {
    return '$average Uitdagingen';
  }

  @override
  String usersNearby(int count) {
    return '$count in de buurt';
  }

  @override
  String get locationSharing => 'Locatie delen';

  @override
  String get othersCanFindYou => 'Anderen kunnen je vinden';

  @override
  String get youAreHidden => 'Je bent verborgen';

  @override
  String get noOneNearby => 'Nog niemand in de buurt';

  @override
  String get waitingForOthers => 'Wachten op anderen...';

  @override
  String get connect => 'Verbinden';

  @override
  String get connectionDeclined => 'Verbinding geweigerd';

  @override
  String get connectionCancelled => 'Verbindingsverzoek geannuleerd';

  @override
  String get welcome => 'Welkom';

  @override
  String get enterEmailStarted => 'Voer je e-mailadres in om te beginnen';

  @override
  String get emailAddress => 'E-mailadres';

  @override
  String get continueButton => 'Doorgaan';
}
