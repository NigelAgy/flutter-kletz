import 'package:flutter/material.dart';
import 'package:frontend/models/history_entry.dart';
import 'package:frontend/models/leaderboard_user.dart';
import 'package:frontend/services/profile_service.dart';
import 'package:frontend/widgets/challenge_history_chart.dart';
import 'package:frontend/widgets/leaderboard.dart';
import 'package:frontend/widgets/challenge_calendar.dart';
import 'package:provider/provider.dart';
import 'package:frontend/viewModels/user_state.dart';
import '../generated/l10n.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<LeaderboardUser> users = [];
  List<HistoryEntry> history = [];
  bool leaderboardLoading = true;
  bool historyLoading = true;
  String currentSort = 'total_points';

  @override
  void initState() {
    super.initState();
    getLeaderboard();
    getHistory();
  }

  void getLeaderboard() async {
    setState(() {
      leaderboardLoading = true;
    });
    
    ProfileService service = ProfileService();
    var data = await service.getLeaderboard(sortBy: currentSort);
    // print('API returned: $data');
    final List<LeaderboardUser> fetchedUsers = data
        .map((e) => LeaderboardUser.fromJson(e))
        .toList();
    
    if (mounted) {
      setState(() {
        users = fetchedUsers;
        leaderboardLoading = false;
      });
    }
  }

  void getHistory() async {
    var data = await ProfileService().getHistory();
    // print('API returned: $data');
    final List<HistoryEntry> fetchedHistory = data
        .map((e) => HistoryEntry.fromJson(e))
        .toList();
    
    if (mounted) {
      setState(() {
        history = fetchedHistory;
        historyLoading = false;
      });
    }
  }

  void _onSortChange(String newSort) {
    setState(() {
      currentSort = newSort;
    });
    getLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();
    final currentUserId = userState.user?.id ?? '';

    // Calculate average challenges
    int average = 0;
    if (history.isNotEmpty) {
      int sum = history.fold(0, (prev, element) => prev + element.amountCompleted);
      average = (sum / history.length).round();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Challenge Chart Section
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).challengesTab,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    '${S.of(context).averageHeader}\n${S.of(context).averageChallenges(average)}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  historyLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ChallengeChart(history: history),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Leaderboard Section
            leaderboardLoading
                ? const Center(child: CircularProgressIndicator())
                : Leaderboard(
                    users: users,
                    currentUserId: currentUserId,
                    onSortChange: _onSortChange,
                    currentSort: currentSort,
                  ),

            const SizedBox(height: 30),

            // Calendar Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: historyLoading
                  ? const SizedBox.shrink()
                  : ChallengeCalendar(history: history),
            ),
            
            const SizedBox(height: 50), // Bottom padding
          ],
        ),
      ),
    );
  }
}
