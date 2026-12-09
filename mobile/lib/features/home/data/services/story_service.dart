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
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: imageFile.path.split('/').last),
      });

      await _dio.post(
        '/api/v1/mobile/stories',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("Create Story Error: ${e.response?.data}");
      throw Exception('Failed to post story');
    }
  }
}