import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:frontend/config/app_config.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  IO.Socket? _socket;
  bool _initialized = false;

  // Callbacks
  Function(dynamic)? onUserJoined;
  Function(List<dynamic>)? onExistingUsers;
  Function(dynamic)? onUserMoved;
  Function(String)? onUserLeft;
  Function(dynamic)? onConnectionRequest;
  Function(dynamic)? onConnectionResponse;
  Function(dynamic)? onStartVerification;
  Function(dynamic)? onReceivePhoto;
  Function()? onChallengeFinished;

  SocketService._internal();

  IO.Socket get socket {
    if (_socket == null) {
      throw Exception('Socket not initialized. Call init() first.');
    }
    return _socket!;
  }

  bool get isInitialized => _initialized;

  void init() {
    if (_initialized && _socket != null) return;

    final String baseUrl = AppConfig.baseUrl;
    // Strip /api if present to get root URL
    final String socketUrl = baseUrl.replaceAll('/api', '');

    _socket = IO.io(socketUrl, IO.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .build());

    _socket!.connect();

    _socket!.onConnect((_) {
      print('✅ Socket Connected');
    });

    _socket!.onDisconnect((_) => print('❌ Socket Disconnected'));

    _socket!.onConnectError((data) => print('❌ Socket Connect Error: $data'));
    _socket!.onError((data) => print('❌ Socket Error: $data'));

    // Listeners
    _socket!.on('user_joined', (data) => onUserJoined?.call(data));
    _socket!.on('existing_users', (data) {
       if (data is List) onExistingUsers?.call(data);
    });
    _socket!.on('user_moved', (data) => onUserMoved?.call(data));
    _socket!.on('user_left', (data) {
      if (data is String) {
        onUserLeft?.call(data);
      } else if (data != null) {
        onUserLeft?.call(data.toString());
      }
    });
    _socket!.on('connection_request', (data) => onConnectionRequest?.call(data));
    _socket!.on('connection_response', (data) => onConnectionResponse?.call(data));
    _socket!.on('start_verification', (data) => onStartVerification?.call(data));
    _socket!.on('receive_photo', (data) => onReceivePhoto?.call(data));
    _socket!.on('challenge_finished', (_) => onChallengeFinished?.call());

    _initialized = true;
  }

  void joinMap(String id, String name, double lat, double lng) {
    if (!_initialized) init();
    _socket!.emit('join_map', {'id': id, 'name': name, 'lat': lat, 'lng': lng});
  }

  void updateLocation(double lat, double lng) {
    if (!_initialized || _socket == null) return;
    _socket!.emit('update_location', {'lat': lat, 'lng': lng});
  }

  void requestConnection(String targetUserId) {
    if (_socket == null) return;
    _socket!.emit('request_connection', targetUserId);
  }

  void respondConnection(String toUserId, bool accepted) {
    if (_socket == null) return;
    _socket!.emit('respond_connection', {'toUserId': toUserId, 'accepted': accepted});
  }

  void sendPhoto(String roomId, String photoUrl) {
    if (_socket == null) return;
    _socket!.emit('send_photo', {'roomId': roomId, 'photoUrl': photoUrl});
  }

  void finishChallenge(String roomId) {
    if (_socket == null) return;
    _socket!.emit('finish_challenge', {'roomId': roomId});
  }

  /// Clears all callbacks without disconnecting the socket
  void clearListeners() {
    onUserJoined = null;
    onExistingUsers = null;
    onUserMoved = null;
    onUserLeft = null;
    onConnectionRequest = null;
    onConnectionResponse = null;
    onStartVerification = null;
    onReceivePhoto = null;
    onChallengeFinished = null;
  }

  /// Fully disconnects and disposes the socket
  void dispose() {
    clearListeners();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _initialized = false;
  }
}
