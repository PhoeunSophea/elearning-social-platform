import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:elearning_social_mobile/features/home/data/models/song_model.dart';


class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:5000';  
  static const String songsPath = '/api/v1/mobile/songs';
}

class SongService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ));
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Options> _authOptions() async {
   

    final token = await _storage.read(key: 'token');
    return Options(
      headers: {
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  List<Song> _parseSongList(Response res) {
    final data = res.data is String ? null : res.data['data'];
    if (data == null) return [];
    return (data as List)
        .map((e) => Song.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Song>> fetchContinueListening({int limit = 10}) async {
    try {
      final res = await _dio.get(
        '${ApiConfig.songsPath}/continue-listening',
        queryParameters: {'limit': limit},
        options: await _authOptions(),
      );
      return _parseSongList(res);
    } on DioException catch (e) {
      throw Exception('Failed to load continue listening: ${e.message}');
    }
  }

  Future<List<Song>> fetchTopSongs({int limit = 10}) async {
    try {
      final res = await _dio.get(
        '${ApiConfig.songsPath}/top',
        queryParameters: {'limit': limit},
        options: await _authOptions(),
      );
      return _parseSongList(res);
    } on DioException catch (e) {
      throw Exception('Failed to load top songs: ${e.message}');
    }
  }

  Future<List<Song>> fetchLikedSongs({int limit = 50}) async {
    try {
      final res = await _dio.get(
        '${ApiConfig.songsPath}/liked',
        queryParameters: {'limit': limit},
        options: await _authOptions(),
      );
      return _parseSongList(res);
    } on DioException catch (e) {
      throw Exception('Failed to load liked songs: ${e.message}');
    }
  }

  Future<void> likeSong(int songId) async {
    try {
      await _dio.post(
        '${ApiConfig.songsPath}/$songId/like',
        options: await _authOptions(),
      );
    } on DioException catch (e) {
      throw Exception('Failed to like song: ${e.message}');
    }
  }

  Future<void> unlikeSong(int songId) async {
    try {
      await _dio.delete(
        '${ApiConfig.songsPath}/$songId/like',
        options: await _authOptions(),
      );
    } on DioException catch (e) {
      throw Exception('Failed to unlike song: ${e.message}');
    }
  }

  Future<void> incrementPlayCount(int songId) async {
    try {
      await _dio.post(
        '${ApiConfig.songsPath}/$songId/play',
        options: await _authOptions(),
      );
    } on DioException catch (e) {
      throw Exception('Failed to record play: ${e.message}');
    }
  }
}