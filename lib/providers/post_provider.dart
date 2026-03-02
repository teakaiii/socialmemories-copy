import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/post.dart';
import '../services/mock_data_service.dart';

/// Provider for managing memory posts with OpenStreetMap
class PostProvider extends ChangeNotifier {
  final MockDataService _mockService = MockDataService();
  
  List<PostModel> _posts = [];
  List<Marker> _markers = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<PostModel> get posts => _posts;
  List<Marker> get markers => _markers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all posts
  Future<void> loadPosts() async {
    _setLoading(true);
    try {
      _mockService.initialize();
      _posts = await _mockService.getAllPosts();
      _createMarkers();
      _setError(null);
    } catch (e) {
      _setError('Failed to load posts: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load posts for a specific user
  Future<void> loadUserPosts(String userId) async {
    _setLoading(true);
    try {
      _posts = await _mockService.getUserPosts(userId);
      _createMarkers();
      _setError(null);
    } catch (e) {
      _setError('Failed to load user posts: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new post
  Future<void> createPost({
    required String userId,
    required String username,
    String? userProfileImage,
    required String title,
    required String content,
    String? imageUrl,
    required double latitude,
    required double longitude,
  }) async {
    _setLoading(true);
    try {
      final post = PostModel(
        id: '', // Will be set by service
        userId: userId,
        username: username,
        userProfileImage: userProfileImage,
        title: title,
        content: content,
        imageUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
        likesCount: 0,
        commentsCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _mockService.createPost(post);
      await loadPosts(); // Refresh all posts
    } catch (e) {
      _setError('Failed to create post: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update a post
  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    try {
      await _mockService.updatePost(postId, data);
      await loadPosts(); // Refresh all posts
    } catch (e) {
      _setError('Failed to update post: $e');
    }
  }

  /// Delete a post
  Future<void> deletePost(String postId) async {
    _setLoading(true);
    try {
      await _mockService.deletePost(postId);
      await loadPosts(); // Refresh all posts
    } catch (e) {
      _setError('Failed to delete post: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Like a post
  Future<void> likePost(String postId, String userId) async {
    try {
      await _mockService.likePost(postId, userId);
      await loadPosts(); // Refresh to update like counts
    } catch (e) {
      _setError('Failed to like post: $e');
    }
  }

  /// Unlike a post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await _mockService.unlikePost(postId, userId);
      await loadPosts(); // Refresh to update like counts
    } catch (e) {
      _setError('Failed to unlike post: $e');
    }
  }

  /// Check if a post is liked by a user
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      return await _mockService.isPostLiked(postId, userId);
    } catch (e) {
      _setError('Failed to check like status: $e');
      return false;
    }
  }

  /// Create OpenStreetMap markers from posts
  void _createMarkers() {
    _markers = _posts.map((post) {
      return Marker(
        point: LatLng(post.latitude, post.longitude),
        width: 40,
        height: 40,
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFF66BB6A),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.place,
            color: Colors.white,
            size: 24,
          ),
        ),
      );
    }).toList();
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _setError(null);
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
