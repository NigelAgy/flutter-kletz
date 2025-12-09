//import 'package:dio/dio.dart';
import 'package:frontend/models/weekly_challenge_item.dart';
//import 'package:frontend/services/api_client.dart';
import 'package:frontend/viewModels/extra_challenge_models.dart';

class ChallengeService {
  // final Dio _dio = ApiClient().dio;

  Future<List<ExtraChallengeCategory>> fetchExtraChallenges() async {
    // Return mock data for now
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
    final List<Map<String, dynamic>> mockData = [
      {
        "id": "4ea2358a-6590-46aa-9472-44a4417cd1b9",
        "title": "Say Hello",
        "description": "Greet someone in your inner circle",
        "points": 2,
        "difficulty": "easy",
        "category": "inner circle",
      },
      {
        "id": "de562c31-6e3e-45d6-94c5-268088bb88e2",
        "title": "Morning Greeting",
        "description": "Say good morning to a friend",
        "points": 2,
        "difficulty": "easy",
        "category": "inner circle",
      },
      {
        "id": "b7c17a9a-4e83-407c-a0cd-303769c7ded3",
        "title": "Check-In",
        "description": "Ask someone how they are doing",
        "points": 2,
        "difficulty": "easy",
        "category": "outer circle",
      },
      {
        "id": "2b7e2f81-9fd7-43dc-94d0-777a307e499a",
        "title": "Give Compliment",
        "description": "Compliment someone",
        "points": 2,
        "difficulty": "easy",
        "category": "strangers",
      },
      {
        "id": "e92251c3-e9b3-447b-b657-b78272741bbf",
        "title": "Share a Joke",
        "description": "Tell a joke to someone",
        "points": 5,
        "difficulty": "medium",
        "category": "inner circle",
      },
      {
        "id": "97983506-4401-4ffb-ae97-d5093d881a03",
        "title": "Ask About Hobby",
        "description": "Ask someone about their hobby",
        "points": 5,
        "difficulty": "medium",
        "category": "outer circle",
      },
      {
        "id": "9839aae7-e4ef-4cf6-a3ec-9925249e9a69",
        "title": "Teach Something",
        "description": "Teach someone a small skill",
        "points": 5,
        "difficulty": "medium",
        "category": "strangers",
      },
      {
        "id": "027715ab-330c-419e-8470-193a104e0036",
        "title": "Dance Challenge",
        "description": "Dance with a stranger for 1 minute",
        "points": 10,
        "difficulty": "hard",
        "category": "strangers",
      },
      {
        "id": "4560fd09-0a07-49a0-aab7-b7ea8ff757a7",
        "title": "Sing Together",
        "description": "Sing a song with someone",
        "points": 10,
        "difficulty": "hard",
        "category": "outer circle",
      },
      {
        "id": "bd4e9b6e-9252-481d-815f-0794c30eda4f",
        "title": "Story Time",
        "description": "Tell a story to someone",
        "points": 10,
        "difficulty": "hard",
        "category": "inner circle",
      },
      {
        "id": "eb1d2da9-dfd2-47e4-8167-7fe7285e12e1",
        "title": "New Greeting",
        "description": "Try a new greeting with someone",
        "points": 2,
        "difficulty": "easy",
        "category": "outer circle",
      },
      {
        "id": "4d7f0273-7957-4d5a-95a8-5b0a2d78417d",
        "title": "Random Question",
        "description": "Ask a random question",
        "points": 5,
        "difficulty": "medium",
        "category": "strangers",
      },
      {
        "id": "d6cd7b47-f259-4fe5-93b1-86161bbd18f5",
        "title": "High-Five",
        "description": "Give a high-five to someone",
        "points": 2,
        "difficulty": "easy",
        "category": "strangers",
      },
      {
        "id": "d19df8e0-9034-4191-9904-70ef0266a0bc",
        "title": "Share Memory",
        "description": "Share a memory with someone",
        "points": 5,
        "difficulty": "medium",
        "category": "inner circle",
      },
      {
        "id": "31682b95-886b-4e86-8b8d-eb088ba56414",
        "title": "Mini Game",
        "description": "Play a 1-min game with someone",
        "points": 10,
        "difficulty": "hard",
        "category": "outer circle",
      },
    ];

    // Group by category
    final Map<String, List<ExtraChallengeItemModel>> grouped = {};

    for (var item in mockData) {
      final category = item['category'] as String;
      if (!grouped.containsKey(category)) {
        grouped[category] = [];
      }

      // Calculate index (1-based within category)
      int index = grouped[category]!.length + 1;

      // Map mock data to model. NOTE: Mock data lacks userChallengeId, so we use challenge id as fallback or empty string.
      // In a real scenario, this comes from user_challenge table.
      grouped[category]!.add(
        ExtraChallengeItemModel(
          userChallengeId:
              item['id'], // Using challenge ID as placeholder for userChallengeId
          challengeId: item['id'],
          title: item['title'],
          description: item['description'],
          points: item['points'],
          difficulty: item['difficulty'],
          category: item['category'],
          index: index,
          isCompleted: false, // Default to false for mock data
        ),
      );
    }

    return grouped.entries.map((entry) {
      return ExtraChallengeCategory(title: entry.key, items: entry.value);
    }).toList();
  }

  Future<bool> completeChallenge(String userChallengeId) async {
    // Mock completion
    await Future.delayed(Duration(milliseconds: 500));
    return true;
  }
}

// Mock data for weekly challenges (keeping existing mock data for now)
WeeklyChallengeItem challenge1 = WeeklyChallengeItem(
  1,
  "Ask someone what they’re into outside of work/school.",
  true,
);

WeeklyChallengeItem challenge2 = WeeklyChallengeItem(
  2,
  "Give someone a genuine non-physical compliment.",
  false,
);

WeeklyChallengeItem challenge3 = WeeklyChallengeItem(
  3,
  "Ask a stranger for a quick recommendation.",
  false,
);

WeeklyChallengeItem challenge4 = WeeklyChallengeItem(
  4,
  "Ask someone what they do for work or study.",
  false,
);

List<WeeklyChallengeItem> challengesData = [
  challenge1,
  challenge2,
  challenge3,
  challenge4,
];
