import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Provider for managing user state and preferences
class UserProvider extends ChangeNotifier {
  String _userName = 'Anonymous User';
  String _userId = 'anonymous_user';
  String? _userProfileImage;
  bool _isLoggedIn = false;

  // Getters
  String get userName => _userName;
  String get userId => _userId;
  String? get userProfileImage => _userProfileImage;
  bool get isLoggedIn => _isLoggedIn;

  /// Load user data from preferences
  Future<void> loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString(AppConstants.userNameKey);
      final isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;
      final userProfileImage = prefs.getString(AppConstants.userProfileImageKey);

      if (isLoggedIn && userName != null && userName.isNotEmpty) {
        _userName = userName;
        _userId = userName.toLowerCase().replaceAll(' ', '_');
        _userProfileImage = userProfileImage;
        _isLoggedIn = true;
      } else {
        _userName = 'Anonymous User';
        _userId = 'anonymous_user';
        _userProfileImage = null;
        _isLoggedIn = false;
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Update user name
  Future<void> updateUserName(String newName) async {
    if (newName.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userNameKey, newName.trim());
      
      _userName = newName.trim();
      _userId = newName.trim().toLowerCase().replaceAll(' ', '_');
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating user name: $e');
      throw Exception('Failed to update name');
    }
  }

  /// Update user profile image
  Future<void> updateUserProfileImage(String? imageUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (imageUrl != null) {
        await prefs.setString(AppConstants.userProfileImageKey, imageUrl);
        _userProfileImage = imageUrl;
      } else {
        await prefs.remove(AppConstants.userProfileImageKey);
        _userProfileImage = null;
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating profile image: $e');
      throw Exception('Failed to update profile image');
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.isLoggedInKey, false);
      
      _userName = 'Anonymous User';
      _userId = 'anonymous_user';
      _userProfileImage = null;
      _isLoggedIn = false;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error logging out: $e');
      throw Exception('Failed to logout');
    }
  }

  /// Login user
  Future<void> login(String userName) async {
    if (userName.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userNameKey, userName.trim());
      await prefs.setBool(AppConstants.isLoggedInKey, true);
      
      _userName = userName.trim();
      _userId = userName.trim().toLowerCase().replaceAll(' ', '_');
      _isLoggedIn = true;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error logging in: $e');
      throw Exception('Failed to login');
    }
  }
}
