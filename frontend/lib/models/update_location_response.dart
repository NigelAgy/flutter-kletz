class UpdateLocationResponse {
  final bool success;
  final String message;

  UpdateLocationResponse({required this.success, required this.message});

  factory UpdateLocationResponse.fromJson(Map<String, dynamic> json) {
    return UpdateLocationResponse(
      success: json['success'] == true, // if missing, false
      message: json['message'] ?? 'Unknown error',
    );
  }
}
