// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a nl locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'nl';

  static String m0(average) => "${average} Uitdagingen";

  static String m1(time) => "Verloopt in ${time}";

  static String m2(points) => "Uitdaging voltooid! +${points} punten";

  static String m3(score) => "${score} Punten";

  static String m4(count) => "${count} in de buurt";

  static String m5(count) =>
      "${Intl.plural(count, one: 'Voltooi nog 1 doel deze week', other: 'Voltooi nog ${count} doelen deze week')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "allGoalsCompleted": MessageLookupByLibrary.simpleMessage(
      "Alle doelen bereikt! 🎉",
    ),
    "averageChallenges": m0,
    "averageHeader": MessageLookupByLibrary.simpleMessage("GEMIDDELDE"),
    "challengeCompleted": MessageLookupByLibrary.simpleMessage(
      "Uitdaging Voltooid",
    ),
    "challengesTab": MessageLookupByLibrary.simpleMessage("Uitdagingen"),
    "completed": MessageLookupByLibrary.simpleMessage("Voltooid"),
    "connect": MessageLookupByLibrary.simpleMessage("Verbinden"),
    "connectionCancelled": MessageLookupByLibrary.simpleMessage(
      "Verbindingsverzoek geannuleerd",
    ),
    "connectionDeclined": MessageLookupByLibrary.simpleMessage(
      "Verbinding geweigerd",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("Doorgaan"),
    "dailyChallengeTitle": MessageLookupByLibrary.simpleMessage(
      "Dagelijkse Uitdaging",
    ),
    "emailAddress": MessageLookupByLibrary.simpleMessage("E-mailadres"),
    "enterEmailStarted": MessageLookupByLibrary.simpleMessage(
      "Voer je e-mailadres in om te beginnen",
    ),
    "expiresIn": m1,
    "extraChallenges": MessageLookupByLibrary.simpleMessage(
      "Extra Uitdagingen",
    ),
    "greatJob": MessageLookupByLibrary.simpleMessage("🎉 Goed gedaan vandaag!"),
    "locationSharing": MessageLookupByLibrary.simpleMessage("Locatie delen"),
    "markAsDone": MessageLookupByLibrary.simpleMessage("Markeer als Klaar"),
    "maybeLater": MessageLookupByLibrary.simpleMessage("Misschien later"),
    "noDailyChallenge": MessageLookupByLibrary.simpleMessage(
      "Geen dagelijkse uitdaging beschikbaar",
    ),
    "noOneNearby": MessageLookupByLibrary.simpleMessage(
      "Nog niemand in de buurt",
    ),
    "noPersonalChallenges": MessageLookupByLibrary.simpleMessage(
      "Geen persoonlijke uitdagingen beschikbaar",
    ),
    "otherUsersTab": MessageLookupByLibrary.simpleMessage("Andere gebruikers"),
    "othersCanFindYou": MessageLookupByLibrary.simpleMessage(
      "Anderen kunnen je vinden",
    ),
    "pointsEarned": m2,
    "profileTab": MessageLookupByLibrary.simpleMessage("Home"),
    "profileTitle": MessageLookupByLibrary.simpleMessage(
      "Dit is het startscherm",
    ),
    "resetButton": MessageLookupByLibrary.simpleMessage("Score resetten"),
    "scoreText": m3,
    "usersNearby": m4,
    "waitingForOthers": MessageLookupByLibrary.simpleMessage(
      "Wachten op anderen...",
    ),
    "weeklyGoalProgress": m5,
    "weeklyGoals": MessageLookupByLibrary.simpleMessage("Wekelijkse Doelen"),
    "welcome": MessageLookupByLibrary.simpleMessage("Welkom"),
    "youAreHidden": MessageLookupByLibrary.simpleMessage("Je bent verborgen"),
  };
}
