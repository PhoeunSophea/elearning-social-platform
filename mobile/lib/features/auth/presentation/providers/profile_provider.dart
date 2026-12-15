import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:elearning_social_mobile/features/auth/data/models/user.dart';
import 'package:elearning_social_mobile/features/auth/data/services/profile_service.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';

// Holds the logged-in user's profile in memory so every screen
// (story avatar, create-post box, profile tab) reads from one place
// instead of each doing its own network call.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileService? service, PostService? postService})
    : _service = service ?? ProfileService(),
      _postService = postService ?? PostService();

  final ProfileService _service;
  final PostService _postService;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  UserStats _stats = UserStats.empty();
  List<PostFeedItem> _posts = [];
  String? _statsError;
  String? _postsError;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserStats get stats => _stats;
  List<PostFeedItem> get posts => List.unmodifiable(_posts);
  String? get postsError => _postsError;
  String? get statsError => _statsError;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _service.getMe();
      try {
        _stats = await _service.getMeStats();
        _statsError = null;
      } catch (e) {
        _statsError = e.toString().replaceFirst('Exception: ', '');
      }
      try {
        _posts = await _postService.getMyPosts(perPage: 60);
        _postsError = null;
      } catch (e) {
        _postsError = e.toString().replaceFirst('Exception: ', '');
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _errorMessage = message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    File? avatarFile,
    File? coverFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _service.updateProfile(
        firstName: firstName,
        lastName: lastName,
        avatarFile: avatarFile,
        coverFile: coverFile,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _currentUser = null;
    notifyListeners();
  }
}
