import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../services/socket_service.dart';
import '../viewModels/user_state.dart';
import '../widgets/map_screen.dart';
import '../styles/colors.dart';
import 'camera_verify_screen.dart';
import '../generated/l10n.dart';

class OtherUsersScreen extends StatefulWidget {
  const OtherUsersScreen({super.key});

  @override
  State<OtherUsersScreen> createState() => _OtherUsersScreenState();
}

class _OtherUsersScreenState extends State<OtherUsersScreen>
    with TickerProviderStateMixin {
  List<MapUser> _onlineUsers = [];
  bool _isWaiting = false;
  String? _pendingConnectionUserId;

  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _floatAnimation;

  final SocketService _socketService = SocketService();
  bool _joinedMap = false;
  bool _wasSharingLocation = false;
  Timer? _locationTimer;
  Timer? _cleanupTimer;
  // Track last known location to avoid redundant updates
  double? _lastLat;
  double? _lastLon;

  @override
  void initState() {
    super.initState();

    // Initialize previous sharing state
    final userState = Provider.of<UserState>(context, listen: false);
    _wasSharingLocation = userState.isSharingLocation;

    // Pulse animation for online indicators
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Float animation for empty state
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Start location update timer - HIGH FREQUENCY (500ms)
    _locationTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _broadcastLocation();
    });

    // Start cleanup timer - Remove users not seen in 30 seconds (High tolerance)
    _cleanupTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        final now = DateTime.now();
        _onlineUsers.removeWhere((u) =>
             u.lastSeen != null && now.difference(u.lastSeen!).inSeconds > 30);
      });
    });

    // Initialize socket listeners immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSocketListeners();
    });
  }

  void _broadcastLocation() {
    if (!mounted) return;
    final userState = Provider.of<UserState>(context, listen: false);
    
    // Only broadcast if sharing is enabled AND we have location data
    if (userState.isSharingLocation && userState.lat != null && userState.lon != null) {
      if (!_joinedMap) {
         // If we haven't joined yet (or got disconnected), join now
         _socketService.joinMap(
          userState.user!.id,
          userState.user!.username,
          userState.lat!,
          userState.lon!,
        );
        _joinedMap = true;
      } else {
        // Normal update
        _socketService.updateLocation(userState.lat!, userState.lon!);
      }
    }
  }

  void _initSocketListeners() {
    final userState = Provider.of<UserState>(context, listen: false);
    if (userState.user == null) return;

    _socketService.init();

    // Re-join map on socket reconnect
    _socketService.onConnectCallback = () {
      if (mounted && userState.isSharingLocation && userState.lat != null && userState.lon != null) {
        _joinedMap = false; // Force re-join next tick
        _broadcastLocation();
      }
    };

    _socketService.onUserJoined = (data) {
      if (data['id'] == userState.user!.id) return;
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
            position: LatLng(
              data['coords']['lat'].toDouble(),
              data['coords']['lng'].toDouble(),
            ),
            photoUrl: oldUser.photoUrl,
            lastSeen: DateTime.now(),
          );
        } else {
             // If we get a move event for a new user, add them
             // This helps if we missed the 'join' event
             try {
                // Construct a partial user until we get more info? 
                // data usually only has id and coords in moved, 
                // but let's see if we can adapt.
                // ideally user_moved should send name/photo too, 
                // OR we just wait for 'existing_users' or 'user_joined'.
                // For now, we'll just ignore or wait for the join.
             } catch(e) {}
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
        Navigator.of(context, rootNavigator: true).pop();
        setState(() {
          _isWaiting = false;
          _pendingConnectionUserId = null;
        });

        if (data['accepted'] != true) {
          _showStyledSnackBar(S.of(context).connectionDeclined, isError: true);
        }
      }
    };

    _socketService.onRequestCancelled = (data) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _showStyledSnackBar(S.of(context).connectionCancelled, isError: true);
      }
    };

    _socketService.onStartVerification = (data) {
      if (_isWaiting) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      
      final roomId = data['roomId'] as String;
      final challenge = data['challenge'] as Map<String, dynamic>?;
      
      setState(() {
        _isWaiting = false;
        _pendingConnectionUserId = null;
      });
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              CameraVerifyScreen(roomId: roomId, challenge: challenge),
        ),
      );
    };
    
    // First attempt to join if location is already present
    _updateSocketState(userState);
  }

  void _updateSocketState(UserState userState) {
    if (userState.user == null) return;
    
    final lat = userState.lat;
    final lon = userState.lon;

    if (lat != null && lon != null) {
      final bool toggledOn = userState.isSharingLocation && !_wasSharingLocation;
      final bool toggledOff = !userState.isSharingLocation && _wasSharingLocation;
      
      if (toggledOn || (!_joinedMap && userState.isSharingLocation)) {
        // Force join map immediately
        _socketService.joinMap(
          userState.user!.id,
          userState.user!.username,
          lat,
          lon,
        );
        _joinedMap = true;
      } else if (toggledOff) {
        // Leave map immediately
        _socketService.leaveMap();
        _joinedMap = false;
      }
      
      // Update state tracking
      _wasSharingLocation = userState.isSharingLocation;
    }
  }

  void _showStyledSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? appColors.red : appColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  MapUser _mapUserFromData(dynamic data) {
    return MapUser(
      id: data['id'],
      name: data['name'],
      position: LatLng(
        (data['coords']['lat'] as num).toDouble(),
        (data['coords']['lng'] as num).toDouble(),
      ),
      photoUrl: data['photoUrl'],
      lastSeen: DateTime.now(),
    );
  }

  void _handleConnect(MapUser user) {
    if (_isWaiting) return;

    _pendingConnectionUserId = user.id;
    _socketService.requestConnection(user.id);
    setState(() => _isWaiting = true);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: _WaitingDialog(
            userName: user.name,
            onCancel: () {
              if (_pendingConnectionUserId != null) {
                _socketService.cancelRequest(_pendingConnectionUserId!);
              }
              Navigator.of(context).pop();
              setState(() {
                _isWaiting = false;
                _pendingConnectionUserId = null;
              });
            },
          ),
        );
      },
    );
  }

  void _showConnectionRequestDialog(dynamic fromUser) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: _ConnectionRequestDialog(
            userName: fromUser['name'],
            onAccept: () {
              _socketService.respondConnection(fromUser['id'], true);
              Navigator.of(context).pop();
            },
            onDecline: () {
              _socketService.respondConnection(fromUser['id'], false);
              Navigator.of(context).pop();
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _cleanupTimer?.cancel();
    _pulseController.dispose();
    _floatController.dispose();
    _socketService.clearListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();

    // Check for location updates whenever the widget rebuilds (due to UserState changes)
    if (mounted) {
       // Using addPostFrameCallback to avoid side-effects during build
       WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateSocketState(userState);
       });
    }

    return Scaffold(
      body: Stack(
        children: [
          // Map
          MapScreen(
            currentUserPosition: LatLng(
              userState.lat ?? 52.3237,
              userState.lon ?? 4.9682,
            ),
            otherUsers: _onlineUsers,
            onUserTap: _handleConnect,
          ),

          // Top gradient overlay for better card visibility
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Header with user count
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                // Online status indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: appColors.blue,
                              boxShadow: [
                                BoxShadow(
                                  color: appColors.blue.withValues(
                                    alpha: 0.5 * _pulseAnimation.value,
                                  ),
                                  blurRadius: 6,
                                  spreadRadius: 2 * _pulseAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(
                        S.of(context).usersNearby(_onlineUsers.length),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Top Overlay: Nearby Users List or Empty State
          Positioned(
            top: MediaQuery.of(context).padding.top + 50,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 190,
              child: _onlineUsers.isEmpty
                  ? _buildEmptyState()
                  : _buildUsersList(),
            ),
          ),

          // Bottom gradient for toggle visibility
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Location Toggle Overlay (Bottom Center)
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            left: 16,
            right: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Icon with animated background
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: userState.isSharingLocation
                              ? appColors.blue.withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          userState.isSharingLocation
                              ? Icons.location_on
                              : Icons.location_off,
                          color: userState.isSharingLocation
                              ? appColors.blue
                              : Colors.grey,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              S.of(context).locationSharing,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userState.isSharingLocation
                                  ? S.of(context).othersCanFindYou
                                  : S.of(context).youAreHidden,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Custom switch
                      GestureDetector(
                        onTap: () => userState.toggleLocationSharing(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 52,
                          height: 30,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: userState.isSharingLocation
                                ? LinearGradient(
                                    colors: [
                                      appColors.blue,
                                      appColors.blue.withValues(alpha: 0.8),
                                    ],
                                  )
                                : null,
                            color: userState.isSharingLocation
                                ? null
                                : Colors.grey.shade300,
                            boxShadow: userState.isSharingLocation
                                ? [
                                    BoxShadow(
                                      color: appColors.blue.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            alignment: userState.isSharingLocation
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: child,
        );
      },
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: appColors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.explore_outlined,
                  size: 32,
                  color: appColors.blue,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                S.of(context).noOneNearby,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.of(context).waitingForOthers,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _onlineUsers.length,
      itemBuilder: (context, index) {
        final user = _onlineUsers[index];
        return _UserCard(
          user: user,
          onConnect: () => _handleConnect(user),
          pulseAnimation: _pulseAnimation,
        );
      },
    );
  }
}

// Premium User Card Widget
class _UserCard extends StatelessWidget {
  final MapUser user;
  final VoidCallback onConnect;
  final Animation<double> pulseAnimation;

  const _UserCard({
    required this.user,
    required this.onConnect,
    required this.pulseAnimation,
  });

  Widget _buildAvatar(String? photoUrl, String name, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: Image.network(
            photoUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackAvatar(name, radius);
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildFallbackAvatar(name, radius);
            },
          ),
        ),
      );
    }
    return _buildFallbackAvatar(name, radius);
  }

  Widget _buildFallbackAvatar(String name, double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: appColors.blue.withValues(alpha: 0.1),
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          fontSize: radius * 0.85,
          fontWeight: FontWeight.bold,
          color: appColors.blue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.95),
                  Colors.white.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.8),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: appColors.blue.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar with online indicator
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            appColors.blue,
                            appColors.blue.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                      child: _buildAvatar(user.photoUrl, user.name, 26),
                    ),
                    // Online indicator with pulse
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: AnimatedBuilder(
                        animation: pulseAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: appColors.blue,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: appColors.blue.withValues(
                                    alpha: 0.4 * pulseAnimation.value,
                                  ),
                                  blurRadius: 6,
                                  spreadRadius: 2 * pulseAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  user.name,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                // Connect button
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: ElevatedButton(
                    onPressed: onConnect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appColors.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.handshake_outlined, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          S.of(context).connect,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Helper widget for waiting dialog avatar
class _WaitingDialogAvatar extends StatelessWidget {
  final String userName;

  const _WaitingDialogAvatar({required this.userName});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: appColors.blue.withValues(alpha: 0.1),
      child: Text(
        userName.isNotEmpty ? userName[0].toUpperCase() : '?',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: appColors.blue,
        ),
      ),
    );
  }
}

// Helper widget for connection request avatar
class _ConnectionRequestAvatar extends StatelessWidget {
  final String userName;

  const _ConnectionRequestAvatar({required this.userName});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 44,
      backgroundColor: Colors.white,
      child: Text(
        userName.isNotEmpty ? userName[0].toUpperCase() : '?',
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: appColors.blue,
        ),
      ),
    );
  }
}

// Styled Waiting Dialog
class _WaitingDialog extends StatefulWidget {
  final String userName;
  final VoidCallback onCancel;

  const _WaitingDialog({required this.userName, required this.onCancel});

  @override
  State<_WaitingDialog> createState() => _WaitingDialogState();
}

class _WaitingDialogState extends State<_WaitingDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated waiting indicator
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer rotating ring
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _controller.value * 2 * 3.14159,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 3,
                          ),
                        ),
                        child: CustomPaint(
                          painter: _ArcPainter(color: appColors.blue),
                        ),
                      ),
                    );
                  },
                ),
                // Avatar in center
                _WaitingDialogAvatar(userName: widget.userName),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Connecting to ${widget.userName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Waiting for response...',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: widget.onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: appColors.red,
                  side: const BorderSide(color: appColors.red, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Arc painter for the waiting animation
class _ArcPainter extends CustomPainter {
  final Color color;

  _ArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawArc(rect, 0, 1.5, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Connection Request Dialog
class _ConnectionRequestDialog extends StatelessWidget {
  final String userName;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _ConnectionRequestDialog({
    required this.userName,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Incoming indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: appColors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_active,
                    size: 16,
                    color: appColors.blue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Connection Request',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: appColors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Avatar
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    appColors.blue,
                    appColors.blue.withValues(alpha: 0.7),
                  ],
                ),
              ),
              child: _ConnectionRequestAvatar(userName: userName),
            ),
            const SizedBox(height: 20),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'wants to connect with you!',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: appColors.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Accept',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onDecline,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey.shade700,
                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Decline',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
