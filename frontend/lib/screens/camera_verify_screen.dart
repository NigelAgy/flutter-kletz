import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../services/api_client.dart';
import '../services/socket_service.dart';
import 'challenge_screen.dart';

class CameraVerifyScreen extends StatefulWidget {
  final String roomId;
  const CameraVerifyScreen({super.key, required this.roomId});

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

      _controller = CameraController(
        firstCamera,
        ResolutionPreset.medium,
      );

      _initializeControllerFuture = _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  void _setupSocketListeners() {
    _socketService.onReceivePhoto = (data) {
      if (mounted) {
        setState(() {
          _otherPhotoUrl = data['photoUrl'];
        });
        _checkAndNavigate();
      }
    };
  }

  @override
  void dispose() {
    _controller?.dispose();
    // Don't clear all listeners, just the photo one if needed
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null || _initializeControllerFuture == null) return;
    
    try {
      await _initializeControllerFuture;
      final image = await _controller!.takePicture();

      setState(() {
        _isUploading = true;
      });

      final apiClient = ApiClient();
      final response = await apiClient.uploadFile('upload/temp', File(image.path));
      
      if (response.statusCode == 200) {
        final relativeUrl = response.data['url'];
        
        // Construct full URL
        final baseUrl = apiClient.dio.options.baseUrl.replaceAll('/api', '');
        final fullUrl = "$baseUrl$relativeUrl";
        
        setState(() {
          _myPhotoUrl = fullUrl;
          _isUploading = false;
        });

        // Send to socket
        _socketService.sendPhoto(widget.roomId, fullUrl);
        
        // Check if we can navigate (other photo may have arrived first)
        _checkAndNavigate();
      } else {
        setState(() => _isUploading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload photo')),
          );
        }
      }
    } catch (e) {
      print('Error taking/uploading picture: $e');
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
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
          ),
        ),
      );
    }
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
                  if (_controller == null || !_controller!.value.isInitialized) {
                    return const Center(
                      child: Text('Camera not available', style: TextStyle(color: Colors.white)),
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
                          icon: const Icon(Icons.close, color: Colors.white, size: 30),
                          onPressed: () => Navigator.of(context).pop(),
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
                              const CircularProgressIndicator(color: Colors.white)
                            else if (_myPhotoUrl == null)
                              GestureDetector(
                                onTap: _takePicture,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 4),
                                    color: Colors.white24,
                                  ),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 40),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                    child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
    );
  }
}
