// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(average) => "${average} Challenges";

  static String m1(time) => "Expires in ${time}";

  static String m2(points) => "Challenge completed! +${points} points";

  static String m3(score) => "${score} Points";

  static String m4(count) => "${count} nearby";

  static String m5(count) =>
      "${Intl.plural(count, one: 'Complete 1 more goal this week', other: 'Complete ${count} more goals this week')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "allGoalsCompleted": MessageLookupByLibrary.simpleMessage(
      "All goals completed! 🎉",
    ),
    "averageChallenges": m0,
    "averageHeader": MessageLookupByLibrary.simpleMessage("AVERAGE"),
    "challengeCompleted": MessageLookupByLibrary.simpleMessage(
      "Challenge Completed",
    ),
    "challengesTab": MessageLookupByLibrary.simpleMessage("Challenges"),
    "completed": MessageLookupByLibrary.simpleMessage("Completed"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectionCancelled": MessageLookupByLibrary.simpleMessage(
      "Connection request was cancelled",
    ),
    "connectionDeclined": MessageLookupByLibrary.simpleMessage(
      "Connection declined",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("Continue"),
    "dailyChallengeTitle": MessageLookupByLibrary.simpleMessage(
      "Daily Challenge",
    ),
    "emailAddress": MessageLookupByLibrary.simpleMessage("Email address"),
    "enterEmailStarted": MessageLookupByLibrary.simpleMessage(
      "Enter your email to get started",
    ),
    "expiresIn": m1,
    "extraChallenges": MessageLookupByLibrary.simpleMessage("Extra Challenges"),
    "greatJob": MessageLookupByLibrary.simpleMessage("🎉 Great job today!"),
    "locationSharing": MessageLookupByLibrary.simpleMessage("Location Sharing"),
    "markAsDone": MessageLookupByLibrary.simpleMessage("Mark as Done"),
    "maybeLater": MessageLookupByLibrary.simpleMessage("Maybe Later"),
    "noDailyChallenge": MessageLookupByLibrary.simpleMessage(
      "No daily challenge available",
    ),
    "noOneNearby": MessageLookupByLibrary.simpleMessage("No one nearby yet"),
    "noPersonalChallenges": MessageLookupByLibrary.simpleMessage(
      "No personal challenges available",
    ),
    "otherUsersTab": MessageLookupByLibrary.simpleMessage("Find Other Users"),
    "othersCanFindYou": MessageLookupByLibrary.simpleMessage(
      "Others can find you",
    ),
    "pointsEarned": m2,
    "profileTab": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileTitle": MessageLookupByLibrary.simpleMessage(
      "This should be the Profile page",
    ),
    "resetButton": MessageLookupByLibrary.simpleMessage("Reset Score"),
    "scoreText": m3,
    "usersNearby": m4,
    "waitingForOthers": MessageLookupByLibrary.simpleMessage(
      "Waiting for others to join...",
    ),
    "weeklyGoalProgress": m5,
    "weeklyGoals": MessageLookupByLibrary.simpleMessage("Weekly Goals"),
    "welcome": MessageLookupByLibrary.simpleMessage("Welcome"),
    "youAreHidden": MessageLookupByLibrary.simpleMessage("You are hidden"),
  };
}
