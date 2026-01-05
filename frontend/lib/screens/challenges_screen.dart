import 'package:flutter/material.dart';
import 'package:frontend/models/challenge_item.dart';
import 'package:frontend/viewModels/extra_challenge_models.dart';
import 'package:frontend/widgets/daily_challenge_card.dart';
import 'package:frontend/widgets/extra_challenge_category_row.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';
import '../widgets/weekly_challenge_card.dart';
import '../services/challenge_service.dart';
import '../generated/l10n.dart';

class ChallengesScreen extends StatefulWidget {
  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<ChallengeItem> personalChallenges = [];
  List<ExtraChallengeCategory> extraChallenges = [];
  ChallengeItem? dailyChallenge = null;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserState>().user;
      if (user != null) {
        _loadAllData(user.id);
      }
    });
  }

  Future<void> _loadAllData(String userId) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ChallengeService();

      final results = await Future.wait([
        service.getPersonalChallenges(userId),
        service.getDailyChallenge(userId),
        service.getRandomChallenges(),
      ]);

      final personalData = results[0] as List<Map<String, dynamic>>;
      final dailyData = results[1] as Map<String, dynamic>;
      final extraData = results[2] as List<Map<String, dynamic>>;

      // Process Personal Challenges
      List<ChallengeItem> fetchedPersonal = [];
      if (personalData.isNotEmpty) {
        fetchedPersonal = personalData
            .map((json) => ChallengeItem.fromJson(json))
            .toList();
      }

      // Process Daily Challenge
      ChallengeItem? fetchedDaily;
      if (!dailyData.containsKey('error')) {
        fetchedDaily = ChallengeItem.fromJson(dailyData);
      }

      // Process Extra Challenges
      List<ExtraChallengeCategory> fetchedExtra = [];
      if (extraData.isNotEmpty) {
        Map<String, List<Map<String, dynamic>>> rawGrouped = {};
        for (var itemJson in extraData) {
          final category = itemJson['category'] as String? ?? 'Other';
          rawGrouped.putIfAbsent(category, () => []).add(itemJson);
        }

        rawGrouped.forEach((category, items) {
          List<ExtraChallengeItemModel> models = [];
          for (int i = 0; i < items.length; i++) {
            models.add(
              ExtraChallengeItemModel.fromJson(items[i], index: i + 1),
            );
          }
          fetchedExtra.add(
            ExtraChallengeCategory(title: category, items: models),
          );
        });
      }

      if (mounted) {
        setState(() {
          personalChallenges = fetchedPersonal;
          dailyChallenge = fetchedDaily;
          extraChallenges = fetchedExtra;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading challenges: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load challenges';
        });
      }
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

      // Update user points in provider
      if (mounted) {
        context.read<UserState>().refreshUser();
      }
    }
  }

  void onIndexChanged(int newIndex) {
    print(personalChallenges[newIndex]);
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF4CAF50);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'hard':
        return const Color(0xFFE53935);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'inner circle':
        return Icons.favorite_rounded;
      case 'outer circle':
        return Icons.group_rounded;
      case 'strangers':
        return Icons.public_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'inner circle':
        return const Color(0xFFE91E63);
      case 'outer circle':
        return const Color(0xFF2196F3);
      case 'strangers':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF607D8B);
    }
  }

  String _formatCategory(String category) {
    return category
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  void _showChallengeDetails(ExtraChallengeItemModel item) {
    final difficultyColor = _getDifficultyColor(item.difficulty);
    final categoryColor = _getCategoryColor(item.category);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Header with category and points
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    _getCategoryIcon(item.category),
                    color: categoryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: categoryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _formatCategory(item.category),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: categoryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: difficultyColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.difficulty.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: difficultyColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Points badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+${item.points}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Title
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 12),

            // Description
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Colors.amber[700],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            if (item.isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      S.of(context).challengeCompleted,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        S.of(context).maybeLater,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onClickDone(item.userChallengeId);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(
                                  Icons.celebration_rounded,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 12),
                                Text(S.of(context).pointsEarned(item.points)),
                              ],
                            ),
                            backgroundColor: const Color(0xFF4CAF50),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF667eea),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            S.of(context).markAsDone,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserState>().user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
                    if (dailyChallenge != null)
                      DailyChallengeCard(
                        dailyChallenge!.title,
                        dailyChallenge!.description,
                        dailyChallenge!.deadline ??
                            DateTime(
                              DateTime.now().year,
                              DateTime.now().month,
                              DateTime.now().day,
                              23,
                              59,
                              59,
                            ),
                        dailyChallenge!.isCompleted,
                        () => onClickDone(dailyChallenge!.id),
                      )
                    else if (!_isLoading)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(S.of(context).noDailyChallenge),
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
                        child: Text(S.of(context).noPersonalChallenges),
                      ),

                    // Extra Challenges Section
                    if (extraChallenges.isNotEmpty) ...[
                      SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            S.of(context).extraChallenges,
                            style: const TextStyle(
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
                              onClickOpen: _showChallengeDetails,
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
