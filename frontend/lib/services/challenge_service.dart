import 'dart:ffi';

import 'package:frontend/models/weekly_challenge_item.dart';
import 'package:frontend/screens/challenges_screen.dart';

WeeklyChallengeItem challenge1 = WeeklyChallengeItem(
    1,
    "Ask someone what they’re into outside of work/school.",
    true
);

WeeklyChallengeItem challenge2 = WeeklyChallengeItem(
    2,
    "Give someone a genuine non-physical compliment.",
    false
);

WeeklyChallengeItem challenge3 = WeeklyChallengeItem(
    3,
    "Ask a stranger for a quick recommendation.",
    false
);

WeeklyChallengeItem challenge4 = WeeklyChallengeItem(
    4,
    "Ask someone what they do for work or study.",
    false
);

List<WeeklyChallengeItem> challengesData = [
  challenge1,
  challenge2,
  challenge3,
  challenge4,
];


