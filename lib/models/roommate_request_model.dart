import 'package:cloud_firestore/cloud_firestore.dart';

class RoommateRequest {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String title;
  final String description;
  final String roomType;
  final String preferredCity;
  final String preferredMajor;
  final String smokingPreference;
  final String sleepSchedule;
  final String studyHabits;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  RoommateRequest({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    required this.title,
    required this.description,
    required this.roomType,
    this.preferredCity = 'Any',
    this.preferredMajor = 'Any',
    this.smokingPreference = 'No Preference',
    this.sleepSchedule = 'Flexible',
    this.studyHabits = 'Moderate',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoommateRequest.fromJson(Map<String, dynamic> json) {
    return RoommateRequest(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Anonymous',
      userAvatar: json['userAvatar'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      roomType: json['roomType'] ?? 'Any',
      preferredCity: json['preferredCity'] ?? 'Any',
      preferredMajor: json['preferredMajor'] ?? 'Any',
      smokingPreference: json['smokingPreference'] ?? 'No Preference',
      sleepSchedule: json['sleepSchedule'] ?? 'Flexible',
      studyHabits: json['studyHabits'] ?? 'Moderate',
      isActive: json['isActive'] ?? true,
      
      // ✅ This uses the helper function to prevent crashes
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'title': title,
      'description': description,
      'roomType': roomType,
      'preferredCity': preferredCity,
      'preferredMajor': preferredMajor,
      'smokingPreference': smokingPreference,
      'sleepSchedule': sleepSchedule,
      'studyHabits': studyHabits,
      'isActive': isActive,
      // ✅ We save as Timestamp so Firebase is happy
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  RoommateRequest copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? title,
    String? description,
    String? roomType,
    String? preferredCity,
    String? preferredMajor,
    String? smokingPreference,
    String? sleepSchedule,
    String? studyHabits,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoommateRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      title: title ?? this.title,
      description: description ?? this.description,
      roomType: roomType ?? this.roomType,
      preferredCity: preferredCity ?? this.preferredCity,
      preferredMajor: preferredMajor ?? this.preferredMajor,
      smokingPreference: smokingPreference ?? this.smokingPreference,
      sleepSchedule: sleepSchedule ?? this.sleepSchedule,
      studyHabits: studyHabits ?? this.studyHabits,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ✅ HELPER FUNCTION: This fixes your empty list error
  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}