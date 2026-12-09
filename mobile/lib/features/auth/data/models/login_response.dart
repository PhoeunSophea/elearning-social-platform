// Matches the Go backend's response envelope:
// {
//   "success": true,
//   "message": "...",
//   "status_code": 200,
//   "data": { "auth": { "token": "...", "token_type": "jwt" } }
// }
class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final String? tokenType;

  LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.tokenType,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final auth = (data != null) ? data['auth'] : null;

    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: auth != null ? auth['token'] as String? : null,
      tokenType: auth != null ? auth['token_type'] as String? : null,
    );
  }
}