import 'package:flutter/foundation.dart';
//import 'dart:io';
import 'package:elearning_social_mobile/features/auth/data/models/user.dart';
import 'package:elearning_social_mobile/features/auth/data/services/profile_service.dart';

// Holds the logged-in user's profile in memory so every screen
// (story avatar, create-post box, profile tab) reads from one place
// instead of each doing its own network call.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileService? service})
      : _service = service ?? ProfileService();

  final ProfileService _service;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _service.getMe();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    dynamic avatarFile, // File? — typed as dynamic here to avoid dart:io import if not needed
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _service.updateProfile(
        firstName: firstName,
        lastName: lastName,
        avatarFile: avatarFile,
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