import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Sign Up: Creates Auth Account AND Firestore Profile
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // 1. Create Auth User
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      // 2. Create Firestore Document (Required for ProfileScreen)
      if (user != null) {
        await _db.collection('users').doc(user.uid).set({
          'id': user.uid,
          'name': name,
          'email': email,
          'major': 'Undeclared', // Default values
          'city': 'Any',
          'year': 1,
          'bio': 'Hi! I am new here.',
          'smokingPreference': 'No Preference',
          'sleepSchedule': 'Flexible',
          'studyHabits': 'Moderate',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'An unknown error occurred';
    }
  }

  // Login
  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'An unknown error occurred';
    }
  }

  // Password Reset
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
  
  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}