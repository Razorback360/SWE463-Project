import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DatabaseSeeder {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedData() async {
    debugPrint("🌱 Starting Database Seed...");

    // 1. Mock Users
    final users = [
      {
        'uid': 'user_1',
        'name': 'Ahmed Al-Rashid',
        'email': 'ahmed@kfupm.edu.sa',
        'major': 'Computer Science',
        'city': 'Riyadh',
        'year': 3,
        'bio': 'CS student passionate about AI. Looking for a quiet study environment.',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Early Bird',
        'studyHabits': 'Heavy Studier',
        'role': 'student',
      },
      {
        'uid': 'user_2',
        'name': 'Khalid Al-Otaibi',
        'email': 'khalid@kfupm.edu.sa',
        'major': 'Electrical Engineering',
        'city': 'Jeddah',
        'year': 4,
        'bio': 'Senior EE student. I play football on weekends. Cleanliness is a priority.',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Flexible',
        'studyHabits': 'Moderate',
        'role': 'student',
      },
      {
        'uid': 'user_3',
        'name': 'Faisal Al-Zahrani',
        'email': 'faisal@kfupm.edu.sa',
        'major': 'Chemical Engineering',
        'city': 'Dammam',
        'year': 2,
        'bio': 'Love cooking and gaming. Looking for a chill roommate.',
        'smokingPreference': 'Smoker',
        'sleepSchedule': 'Night Owl',
        'studyHabits': 'Light Studier',
        'role': 'student',
      },
      {
        'uid': 'user_4',
        'name': 'Omar Al-Saud',
        'email': 'omar@kfupm.edu.sa',
        'major': 'Information Systems',
        'city': 'Khobar',
        'year': 1,
        'bio': 'Freshman looking to make friends. I am easygoing.',
        'smokingPreference': 'No Preference',
        'sleepSchedule': 'Flexible',
        'studyHabits': 'Moderate',
        'role': 'student',
      },
      {
        'uid': 'user_5',
        'name': 'Mohammed Al-Fahad',
        'email': 'mohammed@kfupm.edu.sa',
        'major': 'Mechanical Engineering',
        'city': 'Abha',
        'year': 3,
        'bio': 'Focused on my GPA. Need a roommate who respects quiet hours.',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Early Bird',
        'studyHabits': 'Heavy Studier',
        'role': 'student',
      },
    ];

    // 2. Mock Requests (Linked to Users)
    final requests = [
      {
        'userId': 'user_1',
        'userName': 'Ahmed Al-Rashid',
        'title': 'Quiet CS Student looking for match',
        'description': 'I need a roommate who is also in CS or SWE. I study late but quietly.',
        'roomType': 'Double Room',
        'preferredCity': 'Riyadh',
        'preferredMajor': 'Computer Science',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Early Bird',
        'studyHabits': 'Heavy Studier',
        'createdAt': DateTime.now().subtract(const Duration(days: 2)),
      },
      {
        'userId': 'user_2',
        'userName': 'Khalid Al-Otaibi',
        'title': 'Senior looking for graduation partner',
        'description': 'Need someone serious to share a room with for my final year.',
        'roomType': 'Single Room',
        'preferredCity': 'Jeddah',
        'preferredMajor': 'Engineering',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Flexible',
        'studyHabits': 'Moderate',
        'createdAt': DateTime.now().subtract(const Duration(days: 5)),
      },
      {
        'userId': 'user_3',
        'userName': 'Faisal Al-Zahrani',
        'title': 'Gamer looking for chill vibes',
        'description': 'I have a PS5. Looking for someone who wants to hang out.',
        'roomType': 'Double Room',
        'preferredCity': 'Dammam',
        'preferredMajor': 'Any',
        'smokingPreference': 'Smoker',
        'sleepSchedule': 'Night Owl',
        'studyHabits': 'Light Studier',
        'createdAt': DateTime.now().subtract(const Duration(hours: 12)),
      },
      {
        'userId': 'user_5',
        'userName': 'Mohammed Al-Fahad',
        'title': 'Strictly Academics',
        'description': 'Aiming for 4.0 GPA. No guests after 10 PM please.',
        'roomType': 'Double Room',
        'preferredCity': 'Abha',
        'preferredMajor': 'Mechanical Engineering',
        'smokingPreference': 'Non-Smoker',
        'sleepSchedule': 'Early Bird',
        'studyHabits': 'Heavy Studier',
        'createdAt': DateTime.now().subtract(const Duration(days: 1)),
      },
    ];

    // 3. Write to Firestore
    try {
      // Add Users (using specific IDs so they link correctly)
      for (var user in users) {
        await _db.collection('users').doc(user['uid'] as String).set(user);
      }

      // Add Requests (Auto-ID is fine here)
      for (var request in requests) {
        await _db.collection('requests').add(request);
      }

      debugPrint("✅ Database Seeded Successfully!");
    } catch (e) {
      debugPrint("❌ Error Seeding Database: $e");
    }
  }
}