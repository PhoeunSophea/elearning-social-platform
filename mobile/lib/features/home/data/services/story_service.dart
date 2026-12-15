import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:elearning_social_mobile/core/constants/api_constants.dart';
import 'package:elearning_social_mobile/core/storage/secure_storage.dart';
import 'package:elearning_social_mobile/features/home/data/models/story_model.dart';

class StoryService {
  StoryService({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));

  final Dio _dio;
  final _storage = SecureStorage();

  Future<List<StoryGroup>> getStories() async {
    final token = await _storage.getToken();
    try {
      final response = await _dio.get(
        '/api/v1/mobile/stories',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final List<dynamic> data = response.data['data'] ?? [];
      return data.map((json) => StoryGroup.fromJson(json)).toList();
    } on DioException catch (e) {
      debugPrint("Get Stories Error: ${e.response?.data}");
      throw Exception('Failed to load stories');
    }
  }

  Future<void> createStory(File imageFile) async {
    final token = await _storage.getToken();
    try {
      final bytes = await imageFile.readAsBytes();
      final format = _imageFormat(bytes);
      if (format == null) {
        throw Exception('Choose a JPEG, PNG, or WebP image.');
      }
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: 'story.${format.$1}',
          contentType: DioMediaType('image', format.$2),
        ),
      });

      await _dio.post(
        '/api/v1/mobile/stories',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint(
        'Create Story Error (${e.response?.statusCode}): ${e.response?.data ?? e.message}',
      );
      final responseData = e.response?.data;
      final serverMessage = responseData is Map
          ? (responseData['data'] is Map
                    ? responseData['data']['error']
                    : null) ??
                responseData['message']
          : null;
      throw Exception(
        serverMessage?.toString() ?? e.message ?? 'Could not reach the server.',
      );
    }
  }

  (String, String)? _imageFormat(List<int> bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return ('jpg', 'jpeg');
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return ('png', 'png');
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return ('webp', 'webp');
    }
    return null;
  }

  Future<void> deleteStory(int storyId) async {
    final token = await _storage.getToken();
    try {
      await _dio.delete(
        '/api/v1/mobile/stories/$storyId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint('Delete Story Error: ${e.response?.data}');
      throw Exception('Failed to delete story');
    }
  }

  Future<bool> toggleReaction(int storyId, String type) async {
    final token = await _storage.getToken();
    try {
      final response = await _dio.post(
        '/api/v1/mobile/stories/$storyId/$type',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data['data'] as Map<String, dynamic>? ?? {};
      return data[type == 'like' ? 'liked' : 'saved'] == true;
    } on DioException catch (e) {
      debugPrint('Story reaction Error: ${e.response?.data}');
      throw Exception('Failed to update story reaction');
    }
  }
}
