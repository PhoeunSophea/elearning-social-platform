import 'dart:io';

import 'package:dio/dio.dart';

import 'package:elearning_social_mobile/core/constants/api_constants.dart';
import 'package:elearning_social_mobile/core/storage/secure_storage.dart';
import 'package:elearning_social_mobile/features/auth/data/models/user.dart';
// import 'dart:io';

class ProfileService {
  ProfileService({Dio? dio}) {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
  }

  late final Dio _dio;
  final _storage = SecureStorage();

  // Fetches the currently logged-in user's profile.
  // The backend identifies "who" from the JWT token — no id needed here.
  Future<User> getMe() async {
    try {
      final token = await _storage.getToken();

      final response = await _dio.get(
        ApiConstants.meProfilePath,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final json = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      final userJson = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      return User.fromJson(userJson);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Network error: ${e.message}');
    }
  }

  Future<UserStats> getMeStats() async {
    try {
      final token = await _storage.getToken();

      final response = await _dio.get(
        ApiConstants.meStatsPath,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final json = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      final statsJson = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      return UserStats.fromJson(statsJson);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Network error: ${e.message}');
    }
  }

  // Updates first/last name and optionally the avatar image.
  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    File? avatarFile,
    File? coverFile,
  }) async {
    try {
      final token = await _storage.getToken();

      final formData = FormData.fromMap({
        'first_name': firstName,
        'last_name': lastName,
        if (avatarFile != null)
          'avatar': await MultipartFile.fromFile(
            avatarFile.path,
            filename: avatarFile.path.split('/').last,
          ),
        if (coverFile != null)
          'cover': await MultipartFile.fromFile(
            coverFile.path,
            filename: coverFile.path.split('/').last,
          ),
      });

      final response = await _dio.put(
        ApiConstants.meProfilePath,
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final json = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      final userJson = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      return User.fromJson(userJson);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Network error: ${e.message}');
    }
  }

  //follow
  Future<void> followUser(int userId) async {
    try {
      final token = await _storage.getToken();
      await _dio.post(
        '/api/v1/mobile/users/$userId/follow',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Failed to follow');
    }
  }

  Future<void> unfollowUser(int userId) async {
    try {
      final token = await _storage.getToken();
      await _dio.delete(
        '/api/v1/mobile/users/$userId/follow',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? e.response?.data['message']
          : null;
      throw Exception(serverMessage ?? 'Failed to unfollow');
    }
  }
}
