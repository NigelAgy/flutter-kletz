import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../services/socket_service.dart';
import '../viewModels/user_state.dart';
import '../widgets/map_screen.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_dialog.dart';
import 'camera_verify_screen.dart';

class OtherUsersScreen extends StatefulWidget {
  const OtherUsersScreen({super.key});

  @override
  State<OtherUsersScreen> createState() => _OtherUsersScreenState();
}

class _OtherUsersScreenState extends State<OtherUsersScreen> {
  final SocketService _socketService = SocketService();
  List<MapUser> _onlineUsers = [];
  bool _isWaiting = false;
  // NEW: Track who we're trying to connect to (for cancel functionality)
  String? _pendingConnectionUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSocket();
    });
  }

  void _initSocket() {
    final userState = Provider.of<UserState>(context, listen: false);
    if (userState.user == null) return;

    _socketService.init();

    // Setup listeners
    _socketService.onUserJoined = (data) {
      if (data['id'] == userState.user!.id) return;
      // Prevent duplicates by checking if user already exists
      final exists = _onlineUsers.any((u) => u.id == data['id']);
      if (!exists) {
        setState(() {
          _onlineUsers.add(_mapUserFromData(data));
        });
      }
    };

    _socketService.onExistingUsers = (data) {
      setState(() {
        _onlineUsers = data
            .where((u) => u['id'] != userState.user!.id)
            .map((u) => _mapUserFromData(u))
            .toList();
      });
    };

    _socketService.onUserMoved = (data) {
      setState(() {
        final index = _onlineUsers.indexWhere((u) => u.id == data['id']);
        if (index != -1) {
          final oldUser = _onlineUsers[index];
          _onlineUsers[index] = MapUser(
            id: oldUser.id,
            name: oldUser.name,
            position: LatLng(data['coords']['lat'].toDouble(), data['coords']['lng'].toDouble()),
          );
        }
      });
    };

    _socketService.onUserLeft = (userId) {
      setState(() {
        _onlineUsers.removeWhere((u) => u.id == userId);
      });
    };

    _socketService.onConnectionRequest = (data) {
      _showConnectionRequestDialog(data['from']);
    };

    _socketService.onConnectionResponse = (data) {
      if (_isWaiting) {
        Navigator.of(context, rootNavigator: true).pop(); // Close waiting dialog
        setState(() {
          _isWaiting = false;
          _pendingConnectionUserId = null;
        });
        
        if (data['accepted'] != true) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Connection declined.')),
          );
        }
      }
    };

    // NEW: Handle when the other user cancels their request to us
    _socketService.onRequestCancelled = (data) {
      // Close any open connection request dialog if the requester cancelled
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection request was cancelled.')),
        );
      }
    };

    _socketService.onStartVerification = (data) {
      // Navigate to Camera Screen
      final roomId = data['roomId'] as String;
      // Clear pending state before navigating
      setState(() {
        _isWaiting = false;
        _pendingConnectionUserId = null;
      });
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CameraVerifyScreen(roomId: roomId)),
      );
    };

    // Join map if we have location
    if (userState.lat != null && userState.lon != null) {
      _socketService.joinMap(
        userState.user!.id,
        userState.user!.username,
        userState.lat!,
        userState.lon!,
      );
    }
  }

  MapUser _mapUserFromData(dynamic data) {
    return MapUser(
      id: data['id'],
      name: data['name'],
      position: LatLng(
        (data['coords']['lat'] as num).toDouble(), 
        (data['coords']['lng'] as num).toDouble()
      ),
    );
  }

  void _handleConnect(MapUser user) {
    // Prevent double-clicking
    if (_isWaiting) return;
    
    _pendingConnectionUserId = user.id;
    _socketService.requestConnection(user.id);
    setState(() => _isWaiting = true);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CustomDialog(
        width: 300,
        height: 200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Text(
              "Waiting for ${user.name}...",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            SecondaryButton(
              text: "Stop connection",
              onPressed: () {
                // NEW: Cancel the request on the backend
                if (_pendingConnectionUserId != null) {
                  _socketService.cancelRequest(_pendingConnectionUserId!);
                }
                Navigator.of(dialogContext).pop();
                setState(() {
                  _isWaiting = false;
                  _pendingConnectionUserId = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showConnectionRequestDialog(dynamic fromUser) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CustomDialog(
        width: 300,
        height: 350,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Avatar placeholder
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              "${fromUser['name']} wants to connect!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: "Accept",
              onPressed: () {
                _socketService.respondConnection(fromUser['id'], true);
                Navigator.of(dialogContext).pop();
              },
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              text: "Decline",
              onPressed: () {
                _socketService.respondConnection(fromUser['id'], false);
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Don't dispose socket entirely - just clear local listeners
    _socketService.clearListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();

    return Scaffold(
      body: Stack(
        children: [
          // Map
          MapScreen(
            currentUserPosition: LatLng(
              userState.lat ?? 52.3237, 
              userState.lon ?? 4.9682
            ),
            otherUsers: _onlineUsers,
            onUserTap: _handleConnect,
          ),

          // Top Overlay: Nearby Users List
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _onlineUsers.length,
                itemBuilder: (context, index) {
                  final user = _onlineUsers[index];
                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                         BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          child: Icon(Icons.person),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () => _handleConnect(user),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Connect', style: TextStyle(fontSize: 12, color: Colors.white)),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Location Toggle Overlay (Bottom Center)
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                 color: Colors.white,
                 borderRadius: BorderRadius.circular(30),
                 boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
                 ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Location discoverable", style: TextStyle(fontWeight: FontWeight.bold)),
                  Switch(
                    value: userState.isSharingLocation, 
                    onChanged: (val) => userState.toggleLocationSharing(),
                    activeTrackColor: Colors.green.withValues(alpha: 0.5),
                    thumbColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return Colors.green;
                      }
                      return Colors.grey;
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
