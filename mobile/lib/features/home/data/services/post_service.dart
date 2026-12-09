import 'dart:io';

import 'package:dio/dio.dart';
import 'package:elearning_social_mobile/core/constants/api_constants.dart';
import 'package:elearning_social_mobile/features/home/data/models/comment_model.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:elearning_social_mobile/core/storage/secure_storage.dart'; 
import 'package:flutter/foundation.dart';

class PostService {
  final Dio _dio;

  PostService({Dio? dio}) : _dio = dio ?? Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
    ),
  );

  Future<List<PostFeedItem>> getPosts() async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken(); 

    try {
      // ត្រូវផ្ញើ Query Param តាមទម្រង់ paging_options
      final response = await _dio.get(
        ApiConstants.postsPath,
        queryParameters: {
          'paging_options[page]': 1,     
          'paging_options[perpage]': 10, 
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data']['posts'];
        return data.map((json) => PostFeedItem.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint("Error: ${e.response?.statusCode} - ${e.response?.data}");
      throw Exception('Network error');
    }
  }

   Future<List<PostFeedItem>> getMyPosts({int page = 1, int perPage = 20}) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      final response = await _dio.get(
        '${ApiConstants.postsPath}/me',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data']['posts'];
        return data.map((json) => PostFeedItem.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint("Error: ${e.response?.statusCode} - ${e.response?.data}");
      throw Exception('Network error');
    }
  }
  
  Future<void> createPost(String content, List<File> images, {File? video}) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      final files = <MultipartFile>[];
      for (final file in images) {
        final bytes = await File(file.path).readAsBytes();
        files.add(MultipartFile.fromBytes(bytes,
            filename: file.path.split('/').last));
      }

       //  Video multipart file
        MultipartFile? videoFile;
        if (video != null) {
          final videoBytes = await video.readAsBytes();
          videoFile = MultipartFile.fromBytes(
            videoBytes,
            filename: video.path.split('/').last,
          );
        }

      final formData = FormData.fromMap({
        'content': content,
        if (files.isNotEmpty) 'images': files,
        'video': ?videoFile, 
      });

      final response = await _dio.post(
        ApiConstants.postsPath,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': 'en',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("Post created successfully: ${response.data}");
      }
    } on DioException catch (e) {
      debugPrint("POST ERROR | status: ${e.response?.statusCode} body: ${e.response?.data}");
      throw Exception('Post failed: ${e.response?.data ?? e.message}');
    }
  }

  //reaction
  Future<void> react(int postId, String reactionType) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      await _dio.post(
        '${ApiConstants.postsPath}/$postId/react',
        data: {'reaction_type': reactionType},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("React Error: ${e.response?.data}");
      throw Exception('React failed');
    }
  }

  Future<void> reactComment(int commentId) async {
  final secureStorage = SecureStorage();
  final token = await secureStorage.getToken();

  try {
    await _dio.post(
      '${ApiConstants.postsPath}/comments/$commentId/react',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  } on DioException catch (e) {
    debugPrint("React Comment Error: ${e.response?.data}");
    throw Exception('React comment failed');
  }
}

Future<void> unreactComment(int commentId) async {
  final secureStorage = SecureStorage();
  final token = await secureStorage.getToken();

  try {
    await _dio.delete(
      '${ApiConstants.postsPath}/comments/$commentId/react',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  } on DioException catch (e) {
    debugPrint("Unreact Comment Error: ${e.response?.data}");
    throw Exception('Unreact comment failed');
  }
}

  Future<void> unreact(int postId) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      await _dio.delete(
        '${ApiConstants.postsPath}/$postId/react',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("Unreact Error: ${e.response?.data}");
      throw Exception('Unreact failed');
    }
  }

  Future<List<Comment>> getComments(int postId) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      final response = await _dio.get(
        '${ApiConstants.postsPath}/$postId/comments',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final List<dynamic> data = response.data['data'] ?? [];
      return data.map((json) => Comment.fromJson(json)).toList();
    } on DioException catch (e) {
      debugPrint("Get Comments Error: ${e.response?.data}");
      throw Exception('Failed to load comments');
    }
  }

  Future<Comment> createComment(int postId, String content, {int? parentId}) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      final response = await _dio.post(
        '${ApiConstants.postsPath}/$postId/comments',
        data: {
          'content': content,
          'parent_id': ?parentId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return Comment.fromJson(response.data['data']);
    } on DioException catch (e) {
      debugPrint("Create Comment Error: ${e.response?.data}");
      throw Exception('Failed to post comment');
    }
  }

  Future<void> deleteComment(int commentId) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      await _dio.delete(
        '${ApiConstants.postsPath}/comments/$commentId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("Delete Comment Error: ${e.response?.data}");
      throw Exception('Failed to delete comment');
    }
  }

  //count view
  Future<void> incrementView(int postId) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      await _dio.post(
        '${ApiConstants.postsPath}/$postId/view',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("Increment View Error: ${e.response?.data}");
    
    }
  }

  //share post
  Future<void> sharePost(int postId, {String content = ''}) async {
    final secureStorage = SecureStorage();
    final token = await secureStorage.getToken();

    try {
      await _dio.post(
        '${ApiConstants.postsPath}/$postId/share',
        data: {'content': content},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      debugPrint("Share Error: ${e.response?.data}");
      throw Exception('Failed to share post');
    }
  }

}