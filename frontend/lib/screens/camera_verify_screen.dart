import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../services/api_client.dart';
import '../services/socket_service.dart';
import 'challenge_screen.dart';

class CameraVerifyScreen extends StatefulWidget {
  final String roomId;
  final Map<String, dynamic>? challenge;
  const CameraVerifyScreen({super.key, required this.roomId, this.challenge});

  @override
  State<CameraVerifyScreen> createState() => _CameraVerifyScreenState();
}

class _CameraVerifyScreenState extends State<CameraVerifyScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isUploading = false;
  String? _myPhotoUrl;
  String? _otherPhotoUrl;
  final SocketService _socketService = SocketService();

  @override
  void initState() {
    super.initState();
    _initCamera();
    _setupSocketListeners();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        print('No cameras available');
        return;
      }

      final firstCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(firstCamera, ResolutionPreset.medium);

      _initializeControllerFuture = _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  void _setupSocketListeners() {
    _socketService.onReceivePhoto = (data) {
      print('📸 Received photo from partner: ${data['photoUrl']}');
      if (mounted) {
        setState(() {
          _otherPhotoUrl = data['photoUrl'];
        });
        _checkAndNavigate();
      }
    };

    // NEW: Handle partner leaving the camera/verification screen
    _socketService.onPartnerLeft = () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your partner left the session')),
        );
        Navigator.of(context).pop();
      }
    };
  }

  @override
  void dispose() {
    _controller?.dispose();
    // Clear the specific listeners we set up for this screen
    _socketService.onReceivePhoto = null;
    _socketService.onPartnerLeft = null;
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null || _initializeControllerFuture == null) {
      print('❌ Camera controller not initialized');
      return;
    }

    try {
      await _initializeControllerFuture;
      print('📷 Taking picture...');
      final image = await _controller!.takePicture();
      print('📷 Picture taken: ${image.path}');

      setState(() {
        _isUploading = true;
      });

      final apiClient = ApiClient();
      print('📤 Uploading to: upload/temp');
      final response = await apiClient.uploadFile(
        '/upload/temp',
        File(image.path),
      );
      print('📤 Upload response: ${response.statusCode} - ${response.data}');

      if (response.statusCode == 200) {
        final relativeUrl = response.data['url'];

        // Construct full URL
        final baseUrl = apiClient.dio.options.baseUrl.replaceAll('/api', '');
        final fullUrl = "$baseUrl$relativeUrl";
        print('🔗 Full photo URL: $fullUrl');

        setState(() {
          _myPhotoUrl = fullUrl;
          _isUploading = false;
        });

        // Send to socket
        print('📡 Sending photo to room ${widget.roomId}');
        _socketService.sendPhoto(widget.roomId, fullUrl);

        // Check if we can navigate (other photo may have arrived first)
        _checkAndNavigate();
      } else {
        print('❌ Upload failed with status: ${response.statusCode}');
        setState(() => _isUploading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload photo')),
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌ Error taking/uploading picture: $e');
      print('Stack trace: $stackTrace');
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _checkAndNavigate() {
    if (_myPhotoUrl != null && _otherPhotoUrl != null) {
      // Navigate to Challenge Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChallengeScreen(
            myPhotoUrl: _myPhotoUrl!,
            otherPhotoUrl: _otherPhotoUrl!,
            roomId: widget.roomId,
            challenge: widget.challenge,
          ),
        ),
      );
    }
  }

  // Leave the session and notify partner
  void _leaveSession() {
    _socketService.leaveChallenge(widget.roomId);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _initializeControllerFuture == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (_controller == null ||
                      !_controller!.value.isInitialized) {
                    return const Center(
                      child: Text(
                        'Camera not available',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }
                  return Stack(
                    children: [
                      // Camera Preview
                      SizedBox.expand(child: CameraPreview(_controller!)),

                      // Overlay Text
                      Positioned(
                        top: 60,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            "Take a picture to send to the other user to recognize you",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),

                      // Close button
                      Positioned(
                        top: 40,
                        left: 16,
                        child: IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 30,
                          ),
                          onPressed: _leaveSession, // Notify partner and leave
                        ),
                      ),

                      // Bottom Controls
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Column(
                          children: [
                            if (_isUploading)
                              const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            else if (_myPhotoUrl == null)
                              GestureDetector(
                                onTap: _takePicture,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                    color: Colors.white24,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  "Waiting for other user...",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
    );
  }
}
