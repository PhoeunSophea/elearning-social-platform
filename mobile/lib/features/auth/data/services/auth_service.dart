import 'package:dio/dio.dart';

import 'package:elearning_social_mobile/features/auth/data/models/login_request.dart';
import 'package:elearning_social_mobile/core/constants/api_constants.dart';
import 'package:elearning_social_mobile/features/auth/data/models/login_response.dart';
import 'package:elearning_social_mobile/features/auth/data/models/register_request.dart';

// This service has one job: communicate with the authentication API.
class AuthService {
  AuthService({Dio? dio}) {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            headers: {'Content-Type': 'application/json'},
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
  }

  late final Dio _dio;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.loginPath,
        data: request.toJson(),
      );

      // Convert the API's JSON into a Dart object.
      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Network error: ${e.message}');
    }
  }

  Future<RegisterResult> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.registerPath,
        data: request.toJson(),
      );

      final json = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final userJson = json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : json;

      return RegisterResult(
        id: userJson['id'] as int?,
        email: userJson['email'] as String?,
        username: userJson['username'] as String?,
      );
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Network error: ${e.message}');
    }
  }
}

// Maps the public user returned by the registration endpoint.
class RegisterResult {
  const RegisterResult({this.id, this.username, this.email});

  final int? id;
  final String? email;
  final String? username;
}
