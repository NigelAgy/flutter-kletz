import 'package:flutter/material.dart';
import 'package:frontend/models/history_entry.dart';
import 'package:frontend/models/leaderboard_user.dart';
import 'package:frontend/services/profile_service.dart';
import 'package:frontend/widgets/challenge_history_chart.dart';
import 'package:frontend/widgets/leaderboard.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<LeaderboardUser> users = [];
  List<HistoryEntry> history = [];
  bool leaderboardLoading = true;
  bool historyLoading = true;

  @override
  void initState() {
    super.initState();
    getLeaderboard();
    getHistory();
  }

  void getLeaderboard() async {
    ProfileService service = ProfileService();
    var data = await service.getLeaderboard();
    print('API returned: $data');
    final List<LeaderboardUser> fetchedUsers = data
        .map((e) => LeaderboardUser.fromJson(e))
        .toList();
    setState(() {
      users = fetchedUsers;
      leaderboardLoading = false;
    });
  }

  void getHistory() async {
    var data = await ProfileService().getHistory();
    print('API returned: $data');
    final List<HistoryEntry> fetchedHistory = data
        .map((e) => HistoryEntry.fromJson(e))
        .toList();
    setState(() {
      history = fetchedHistory;
      historyLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          historyLoading
              ? const Center(child: CircularProgressIndicator())
              : ChallengeChart(history: history),
          SizedBox(height: 30),
          leaderboardLoading
              ? const Center(child: CircularProgressIndicator())
              : Leaderboard(users: users),
        ],
      ),
    );
  }
}
