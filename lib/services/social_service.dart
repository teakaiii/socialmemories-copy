import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/follow.dart';
import '../models/comment.dart';
import 'firebase_service.dart';

/// Service for managing social features like follows, likes, and comments
class SocialService {
  final FirebaseService _firebaseService = FirebaseService.instance;

  /// Follow a user
  Future<void> followUser(String followerId, String followingId) async {
    try {
      // Create follow relationship
      FollowModel follow = FollowModel(
        id: '',
        followerId: followerId,
        followingId: followingId,
        createdAt: DateTime.now(),
      );

      await _firebaseService.followersCollection
          .doc('${followingId}_$followerId')
          .set(follow.toFirestore());

      await _firebaseService.followingCollection
          .doc('${followerId}_$followingId')
          .set(follow.toFirestore());

      // Update follower and following counts
      await _updateFollowCounts(followerId, followingId);
    } catch (e) {
      throw 'Failed to follow user: $e';
    }
  }

  /// Unfollow a user
  Future<void> unfollowUser(String followerId, String followingId) async {
    try {
      // Remove follow relationship
      await _firebaseService.followersCollection
          .doc('${followingId}_$followerId')
          .delete();

      await _firebaseService.followingCollection
          .doc('${followerId}_$followingId')
          .delete();

      // Update follower and following counts
      await _updateFollowCounts(followerId, followingId, isUnfollow: true);
    } catch (e) {
      throw 'Failed to unfollow user: $e';
    }
  }

  /// Update follower and following counts
  Future<void> _updateFollowCounts(String followerId, String followingId, {bool isUnfollow = false}) async {
    final increment = isUnfollow ? -1 : 1;

    // Update following count for follower
    await _firebaseService.usersCollection.doc(followerId).update({
      'followingCount': FieldValue.increment(increment),
    });

    // Update followers count for following
    await _firebaseService.usersCollection.doc(followingId).update({
      'followersCount': FieldValue.increment(increment),
    });
  }

  /// Check if current user follows another user
  Future<bool> isFollowing(String followerId, String followingId) async {
    try {
      DocumentSnapshot doc = await _firebaseService.followingCollection
          .doc('${followerId}_$followingId')
          .get();
      
      return doc.exists;
    } catch (e) {
      throw 'Failed to check follow status: $e';
    }
  }

  /// Get user's followers
  Future<List<UserModel>> getFollowers(String userId) async {
    try {
      QuerySnapshot snapshot = await _firebaseService.followersCollection
          .where('followingId', isEqualTo: userId)
          .get();

      List<String> followerIds = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['followerId'] as String)
          .toList();

      if (followerIds.isEmpty) return [];

      // Get user documents for followers
      QuerySnapshot usersSnapshot = await _firebaseService.usersCollection
          .where(FieldPath.documentId, whereIn: followerIds)
          .get();

      return usersSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get followers: $e';
    }
  }

  /// Get users that current user follows
  Future<List<UserModel>> getFollowing(String userId) async {
    try {
      QuerySnapshot snapshot = await _firebaseService.followingCollection
          .where('followerId', isEqualTo: userId)
          .get();

      List<String> followingIds = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['followingId'] as String)
          .toList();

      if (followingIds.isEmpty) return [];

      // Get user documents for following
      QuerySnapshot usersSnapshot = await _firebaseService.usersCollection
          .where(FieldPath.documentId, whereIn: followingIds)
          .get();

      return usersSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get following: $e';
    }
  }

  /// Add comment to a post
  Future<void> addComment({
    required String postId,
    required String userId,
    required String username,
    String? userProfileImage,
    required String content,
  }) async {
    try {
      CommentModel comment = CommentModel(
        id: '',
        postId: postId,
        userId: userId,
        username: username,
        userProfileImage: userProfileImage,
        content: content,
        createdAt: DateTime.now(),
      );

      await _firebaseService.commentsCollection.add(comment.toFirestore());

      // Update comments count
      await _firebaseService.postsCollection.doc(postId).update({
        'commentsCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'Failed to add comment: $e';
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId, String postId) async {
    try {
      await _firebaseService.commentsCollection.doc(commentId).delete();

      // Update comments count
      await _firebaseService.postsCollection.doc(postId).update({
        'commentsCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'Failed to delete comment: $e';
    }
  }

  /// Get comments for a post
  Future<List<CommentModel>> getComments(String postId) async {
    try {
      QuerySnapshot snapshot = await _firebaseService.commentsCollection
          .where('postId', isEqualTo: postId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CommentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get comments: $e';
    }
  }

  /// Like a post
  Future<void> likePost(String postId, String userId) async {
    try {
      LikeModel like = LikeModel(
        id: '',
        postId: postId,
        userId: userId,
        createdAt: DateTime.now(),
      );

      await _firebaseService.likesCollection
          .doc('${postId}_$userId')
          .set(like.toFirestore());

      // Update likes count
      await _firebaseService.postsCollection.doc(postId).update({
        'likesCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'Failed to like post: $e';
    }
  }

  /// Unlike a post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await _firebaseService.likesCollection
          .doc('${postId}_$userId')
          .delete();

      // Update likes count
      await _firebaseService.postsCollection.doc(postId).update({
        'likesCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'Failed to unlike post: $e';
    }
  }

  /// Check if user liked a post
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      DocumentSnapshot doc = await _firebaseService.likesCollection
          .doc('${postId}_$userId')
          .get();
      
      return doc.exists;
    } catch (e) {
      throw 'Failed to check like status: $e';
    }
  }

  /// Get users who liked a post
  Future<List<UserModel>> getPostLikes(String postId) async {
    try {
      QuerySnapshot snapshot = await _firebaseService.likesCollection
          .where('postId', isEqualTo: postId)
          .get();

      List<String> userIds = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['userId'] as String)
          .toList();

      if (userIds.isEmpty) return [];

      // Get user documents
      QuerySnapshot usersSnapshot = await _firebaseService.usersCollection
          .where(FieldPath.documentId, whereIn: userIds)
          .get();

      return usersSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get post likes: $e';
    }
  }

  /// Search users by username
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      QuerySnapshot snapshot = await _firebaseService.usersCollection
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThanOrEqualTo: query + '\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to search users: $e';
    }
  }
}
