import 'package:flutter/material.dart';
import 'package:frontend/models/leaderboard_user.dart';
import 'package:frontend/services/profile_service.dart';
import 'package:frontend/widgets/leaderboard.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<LeaderboardUser> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    getLeaderboard();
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
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Leaderboard(users: users),
      
    );
  }
}
