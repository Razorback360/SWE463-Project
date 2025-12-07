import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dormlink/models/user_model.dart';

class UserService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<AppUser> _users = [];
  AppUser? _currentUser;
  bool _isLoading = false;

  List<AppUser> get users => _users;
  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Initialize: Listen to Auth State and Fetch Users
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    // 1. Listen for auth changes (Login/Logout)
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _fetchCurrentUser(user.uid);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });

    // 2. Fetch all users (For directory/search features)
    // Note: In a huge app, you wouldn't fetch *all* users at once.
    try {
      final snapshot = await _db.collection('users').get();
      _users = snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint("Error fetching users: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchCurrentUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _currentUser = AppUser.fromJson(doc.data()!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching current user: $e");
    }
  }

  // Save/Update User Profile
  Future<void> updateUser(AppUser user) async {
    try {
      await _db.collection('users').doc(user.id).set(user.toJson(), SetOptions(merge: true));
      
      // Update local state
      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = user;
      }
      if (_currentUser?.id == user.id) {
        _currentUser = user;
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error updating user: $e");
      rethrow;
    }
  }

  AppUser? getUserById(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }
}