// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Dit is het startscherm`
  String get profileTitle {
    return Intl.message(
      'Dit is het startscherm',
      name: 'profileTitle',
      desc: '',
      args: [],
    );
  }

  /// `{score} Punten`
  String scoreText(Object score) {
    return Intl.message(
      '$score Punten',
      name: 'scoreText',
      desc: 'Text showing the user\'s score',
      args: [score],
    );
  }

  /// `Score resetten`
  String get resetButton {
    return Intl.message(
      'Score resetten',
      name: 'resetButton',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get profileTab {
    return Intl.message('Home', name: 'profileTab', desc: '', args: []);
  }

  /// `Uitdagingen`
  String get challengesTab {
    return Intl.message(
      'Uitdagingen',
      name: 'challengesTab',
      desc: '',
      args: [],
    );
  }

  /// `Andere gebruikers`
  String get otherUsersTab {
    return Intl.message(
      'Andere gebruikers',
      name: 'otherUsersTab',
      desc: '',
      args: [],
    );
  }

  /// `Dagelijkse Uitdaging`
  String get dailyChallengeTitle {
    return Intl.message(
      'Dagelijkse Uitdaging',
      name: 'dailyChallengeTitle',
      desc: '',
      args: [],
    );
  }

  /// `🎉 Goed gedaan vandaag!`
  String get greatJob {
    return Intl.message(
      '🎉 Goed gedaan vandaag!',
      name: 'greatJob',
      desc: '',
      args: [],
    );
  }

  /// `Verloopt in {time}`
  String expiresIn(String time) {
    return Intl.message(
      'Verloopt in $time',
      name: 'expiresIn',
      desc: '',
      args: [time],
    );
  }

  /// `Uitdaging Voltooid`
  String get challengeCompleted {
    return Intl.message(
      'Uitdaging Voltooid',
      name: 'challengeCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Markeer als Klaar`
  String get markAsDone {
    return Intl.message(
      'Markeer als Klaar',
      name: 'markAsDone',
      desc: '',
      args: [],
    );
  }

  /// `Wekelijkse Doelen`
  String get weeklyGoals {
    return Intl.message(
      'Wekelijkse Doelen',
      name: 'weeklyGoals',
      desc: '',
      args: [],
    );
  }

  /// `Alle doelen bereikt! 🎉`
  String get allGoalsCompleted {
    return Intl.message(
      'Alle doelen bereikt! 🎉',
      name: 'allGoalsCompleted',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{Voltooi nog 1 doel deze week} other{Voltooi nog {count} doelen deze week}}`
  String weeklyGoalProgress(int count) {
    return Intl.plural(
      count,
      one: 'Voltooi nog 1 doel deze week',
      other: 'Voltooi nog $count doelen deze week',
      name: 'weeklyGoalProgress',
      desc: '',
      args: [count],
    );
  }

  /// `Geen dagelijkse uitdaging beschikbaar`
  String get noDailyChallenge {
    return Intl.message(
      'Geen dagelijkse uitdaging beschikbaar',
      name: 'noDailyChallenge',
      desc: '',
      args: [],
    );
  }

  /// `Geen persoonlijke uitdagingen beschikbaar`
  String get noPersonalChallenges {
    return Intl.message(
      'Geen persoonlijke uitdagingen beschikbaar',
      name: 'noPersonalChallenges',
      desc: '',
      args: [],
    );
  }

  /// `Extra Uitdagingen`
  String get extraChallenges {
    return Intl.message(
      'Extra Uitdagingen',
      name: 'extraChallenges',
      desc: '',
      args: [],
    );
  }

  /// `Misschien later`
  String get maybeLater {
    return Intl.message(
      'Misschien later',
      name: 'maybeLater',
      desc: '',
      args: [],
    );
  }

  /// `Uitdaging voltooid! +{points} punten`
  String pointsEarned(int points) {
    return Intl.message(
      'Uitdaging voltooid! +$points punten',
      name: 'pointsEarned',
      desc: '',
      args: [points],
    );
  }

  /// `Voltooid`
  String get completed {
    return Intl.message('Voltooid', name: 'completed', desc: '', args: []);
  }

  /// `GEMIDDELDE`
  String get averageHeader {
    return Intl.message(
      'GEMIDDELDE',
      name: 'averageHeader',
      desc: '',
      args: [],
    );
  }

  /// `{average} Uitdagingen`
  String averageChallenges(int average) {
    return Intl.message(
      '$average Uitdagingen',
      name: 'averageChallenges',
      desc: '',
      args: [average],
    );
  }

  /// `{count} in de buurt`
  String usersNearby(int count) {
    return Intl.message(
      '$count in de buurt',
      name: 'usersNearby',
      desc: '',
      args: [count],
    );
  }

  /// `Locatie delen`
  String get locationSharing {
    return Intl.message(
      'Locatie delen',
      name: 'locationSharing',
      desc: '',
      args: [],
    );
  }

  /// `Anderen kunnen je vinden`
  String get othersCanFindYou {
    return Intl.message(
      'Anderen kunnen je vinden',
      name: 'othersCanFindYou',
      desc: '',
      args: [],
    );
  }

  /// `Je bent verborgen`
  String get youAreHidden {
    return Intl.message(
      'Je bent verborgen',
      name: 'youAreHidden',
      desc: '',
      args: [],
    );
  }

  /// `Nog niemand in de buurt`
  String get noOneNearby {
    return Intl.message(
      'Nog niemand in de buurt',
      name: 'noOneNearby',
      desc: '',
      args: [],
    );
  }

  /// `Wachten op anderen...`
  String get waitingForOthers {
    return Intl.message(
      'Wachten op anderen...',
      name: 'waitingForOthers',
      desc: '',
      args: [],
    );
  }

  /// `Verbinden`
  String get connect {
    return Intl.message('Verbinden', name: 'connect', desc: '', args: []);
  }

  /// `Verbinding geweigerd`
  String get connectionDeclined {
    return Intl.message(
      'Verbinding geweigerd',
      name: 'connectionDeclined',
      desc: '',
      args: [],
    );
  }

  /// `Verbindingsverzoek geannuleerd`
  String get connectionCancelled {
    return Intl.message(
      'Verbindingsverzoek geannuleerd',
      name: 'connectionCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Welkom`
  String get welcome {
    return Intl.message('Welkom', name: 'welcome', desc: '', args: []);
  }

  /// `Voer je e-mailadres in om te beginnen`
  String get enterEmailStarted {
    return Intl.message(
      'Voer je e-mailadres in om te beginnen',
      name: 'enterEmailStarted',
      desc: '',
      args: [],
    );
  }

  /// `E-mailadres`
  String get emailAddress {
    return Intl.message(
      'E-mailadres',
      name: 'emailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Doorgaan`
  String get continueButton {
    return Intl.message('Doorgaan', name: 'continueButton', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'nl'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
