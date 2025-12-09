import 'package:flutter/material.dart';
import 'package:frontend/models/challenge_item.dart';
import 'package:frontend/viewModels/extra_challenge_models.dart';
import 'package:frontend/widgets/daily_challenge_card.dart';
import 'package:frontend/widgets/extra_challenge_category_row.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';
import '../widgets/weekly_challenge_card.dart';
import '../services/challenge_service.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  _ChallengesScreenState createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<ChallengeItem> personalChallenges = [];
  List<ExtraChallengeCategory> extraChallenges = [];
  ChallengeItem? dailyChallenge = null;
  bool _hasLoadedChallenge = false; // prevent multiple fetches
  bool _isLoading = true;
  String? _errorMessage;

  void _loadPersonalChallenge(String userId) async {
    try {
      ChallengeService service = ChallengeService();
      final data = await service.getPersonalChallenges(userId);

      if (data.isNotEmpty) {
        final fetchedChallenges = data
            .map((json) => ChallengeItem.fromJson(json))
            .toList();
        setState(() {
          personalChallenges = fetchedChallenges;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading personal challenges: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load personal challenges';
      });
    }
  }

  void _loadDailyChallenge(String userId) async {
    try {
      ChallengeService service = ChallengeService();
      final data = await service.getDailyChallenge(userId);

      if (data.containsKey('error')) {
        print('Error loading daily challenge: ${data['error']}');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      ChallengeItem newDailyChallenge = ChallengeItem.fromJson(data);
      setState(() {
        dailyChallenge = newDailyChallenge;
      });
    } catch (e) {
      print('Error loading daily challenge: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _loadExtraChallenges() async {
    try {
      ChallengeService service = ChallengeService();
      final data = await service.getRandomChallenges();

      if (data.isNotEmpty) {
        // Group by category
        final Map<String, List<ExtraChallengeItemModel>> grouped = {};

        for (var itemJson in data) {
          // Temporarily create model without index to get category
          // We will assign index within category later
          final category = itemJson['category'] as String? ?? 'Other';
          if (!grouped.containsKey(category)) {
            grouped[category] = [];
          }

          // We'll map properly after grouping to assign indices
        }

        // Second pass to create models with correct indices
        List<ExtraChallengeCategory> categories = [];

        // Group raw data first
        Map<String, List<Map<String, dynamic>>> rawGrouped = {};
        for (var itemJson in data) {
          final category = itemJson['category'] as String? ?? 'Other';
          if (!rawGrouped.containsKey(category)) {
            rawGrouped[category] = [];
          }
          rawGrouped[category]!.add(itemJson);
        }

        rawGrouped.forEach((category, items) {
          List<ExtraChallengeItemModel> models = [];
          for (int i = 0; i < items.length; i++) {
            models.add(
              ExtraChallengeItemModel.fromJson(items[i], index: i + 1),
            );
          }
          categories.add(
            ExtraChallengeCategory(title: category, items: models),
          );
        });

        setState(() {
          extraChallenges = categories;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading extra challenges: $e');
      // Don't set error message here as it might override other errors or show error when other parts loaded fine
    }
  }

  void onClickDone(String userChallengeId) async {
    ChallengeService service = ChallengeService();
    final success = await service.completeChallenge(userChallengeId);

    if (success) {
      setState(() {
        // Update local state for personal challenges
        final index = personalChallenges.indexWhere(
          (c) => c.id == userChallengeId,
        );
        if (index != -1) personalChallenges[index].isCompleted = true;

        // Update local state for daily challenge
        if (dailyChallenge != null && dailyChallenge!.id == userChallengeId) {
          dailyChallenge!.isCompleted = true;
        }

        // Update local state for extra challenges
        for (var category in extraChallenges) {
          final itemIndex = category.items.indexWhere(
            (i) => i.userChallengeId == userChallengeId,
          );
          if (itemIndex != -1) {
            // Create a new item with completed status (since fields are final)
            final oldItem = category.items[itemIndex];
            category.items[itemIndex] = ExtraChallengeItemModel(
              userChallengeId: oldItem.userChallengeId,
              challengeId: oldItem.challengeId,
              title: oldItem.title,
              description: oldItem.description,
              points: oldItem.points,
              difficulty: oldItem.difficulty,
              category: oldItem.category,
              index: oldItem.index,
              isCompleted: true,
            );
          }
        }
      });

      // Update user points in provider if needed (usually handled by listener or refetch)
      // context.read<UserState>().refreshUser();
    }
  }

  void onIndexChanged(int newIndex) {
    print(personalChallenges[newIndex]);
  }

  void _showExtraChallengeDialog(ExtraChallengeItemModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.description),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 20),
                SizedBox(width: 4),
                Text(
                  '${item.points} points',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.difficulty.toUpperCase(),
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onClickDone(item.userChallengeId);
            },
            child: Text('Complete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserState>().user!;
    final userId = user.id;

    // Only fetch if user exists and we haven't loaded the challenge yet
    if (!_hasLoadedChallenge) {
      _hasLoadedChallenge = true; // mark as fetched
      _loadPersonalChallenge(userId);
      _loadDailyChallenge(userId);
      _loadExtraChallenges();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (_errorMessage != null)
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    DailyChallengeCard(
                      dailyChallenge?.title ?? 'No Title',
                      dailyChallenge?.description ?? '',
                      DateTime.now().add(Duration(minutes: 1)),
                      dailyChallenge?.isCompleted ?? false,
                      dailyChallenge != null
                          ? () => onClickDone(dailyChallenge!.id)
                          : () {},
                    ),
                    if (personalChallenges.isNotEmpty)
                      WeeklyChallengeCard(
                        personalChallenges,
                        0,
                        (index) => onClickDone(personalChallenges[index].id),
                        onIndexChanged,
                      )
                    else if (!_isLoading && personalChallenges.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No personal challenges available'),
                      ),

                    // Extra Challenges Section
                    if (extraChallenges.isNotEmpty) ...[
                      SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Extra Challenges',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      ...extraChallenges
                          .map(
                            (category) => ExtraChallengeCategoryRow(
                              title: category.title,
                              items: category.items,
                              onClickOpen: _showExtraChallengeDialog,
                            ),
                          )
                          .toList(),
                    ],

                    SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
      ),
    );
  }
}
