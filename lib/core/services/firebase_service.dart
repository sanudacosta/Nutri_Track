import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;
  static FirebaseMessaging get messaging => FirebaseMessaging.instance;

  // Initialize Firebase
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  // Get current user
  static User? get currentUser => auth.currentUser;

  // Get current user ID
  static String? get currentUserId => auth.currentUser?.uid;

  // Check if user is logged in
  static bool get isLoggedIn => auth.currentUser != null;

  // Stream of auth state changes
  static Stream<User?> get authStateChanges => auth.authStateChanges();
}
