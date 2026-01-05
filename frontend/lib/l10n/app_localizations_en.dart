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

  @override
  String get dailyChallengeTitle => 'Daily Challenge';

  @override
  String get greatJob => '🎉 Great job today!';

  @override
  String expiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get challengeCompleted => 'Challenge Completed';

  @override
  String get markAsDone => 'Mark as Done';

  @override
  String get weeklyGoals => 'Weekly Goals';

  @override
  String get allGoalsCompleted => 'All goals completed! 🎉';

  @override
  String weeklyGoalProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $count more goals this week',
      one: 'Complete 1 more goal this week',
    );
    return '$_temp0';
  }

  @override
  String get noDailyChallenge => 'No daily challenge available';

  @override
  String get noPersonalChallenges => 'No personal challenges available';

  @override
  String get extraChallenges => 'Extra Challenges';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String pointsEarned(int points) {
    return 'Challenge completed! +$points points';
  }

  @override
  String get completed => 'Completed';

  @override
  String get averageHeader => 'AVERAGE';

  @override
  String averageChallenges(int average) {
    return '$average Challenges';
  }

  @override
  String usersNearby(int count) {
    return '$count nearby';
  }

  @override
  String get locationSharing => 'Location Sharing';

  @override
  String get othersCanFindYou => 'Others can find you';

  @override
  String get youAreHidden => 'You are hidden';

  @override
  String get noOneNearby => 'No one nearby yet';

  @override
  String get waitingForOthers => 'Waiting for others to join...';

  @override
  String get connect => 'Connect';

  @override
  String get connectionDeclined => 'Connection declined';

  @override
  String get connectionCancelled => 'Connection request was cancelled';

  @override
  String get welcome => 'Welcome';

  @override
  String get enterEmailStarted => 'Enter your email to get started';

  @override
  String get emailAddress => 'Email address';

  @override
  String get continueButton => 'Continue';
}
