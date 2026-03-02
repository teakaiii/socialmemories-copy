import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Firebase service class to initialize and manage Firebase services
class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();
  
  FirebaseService._();

  /// Initialize Firebase services
  Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      print('Firebase initialized successfully');
    } catch (e) {
      print('Failed to initialize Firebase: $e');
      rethrow;
    }
  }

  /// Get Firestore instance
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Reference to users collection
  CollectionReference get usersCollection => firestore.collection('users');

  /// Reference to posts collection
  CollectionReference get postsCollection => firestore.collection('posts');

  /// Reference to comments collection
  CollectionReference get commentsCollection => firestore.collection('comments');

  /// Reference to followers collection
  CollectionReference get followersCollection => firestore.collection('followers');

  /// Reference to following collection
  CollectionReference get followingCollection => firestore.collection('following');

  /// Reference to likes collection
  CollectionReference get likesCollection => firestore.collection('likes');
}
