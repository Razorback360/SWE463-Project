import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dormlink/models/roommate_request_model.dart';

class RoommateRequestService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  List<RoommateRequest> _requests = [];
  bool _isLoading = false;

  List<RoommateRequest> get requests => _requests;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get all requests ordered by date
      final snapshot = await _db
          .collection('requests')
          .orderBy('createdAt', descending: true)
          .get();

      _requests = snapshot.docs.map((doc) {
        // We ensure the ID from Firestore matches the model ID
        final data = doc.data();
        data['id'] = doc.id; 
        return RoommateRequest.fromJson(data);
      }).toList();

    } catch (e) {
      debugPrint('Error loading requests: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRequest(RoommateRequest request) async {
    try {
      // Create a reference first to get the ID
      final docRef = _db.collection('requests').doc();
      
      final newRequest = request.copyWith(
        id: docRef.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set(newRequest.toJson());

      // Update local list instantly
      _requests.insert(0, newRequest);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding request: $e");
    }
  }

  Future<void> updateRequest(RoommateRequest request) async {
    try {
      final updatedRequest = request.copyWith(updatedAt: DateTime.now());
      
      await _db.collection('requests').doc(request.id).update(updatedRequest.toJson());

      final index = _requests.indexWhere((r) => r.id == request.id);
      if (index != -1) {
        _requests[index] = updatedRequest;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating request: $e");
    }
  }

  Future<void> deleteRequest(String requestId) async {
    try {
      await _db.collection('requests').doc(requestId).delete();
      _requests.removeWhere((r) => r.id == requestId);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting request: $e");
    }
  }

  // Keep your existing filter logic, it works fine on the local list!
  List<RoommateRequest> filterRequests({
    String? city,
    String? major,
    String? smokingPreference,
    String? sleepSchedule,
    String? studyHabits,
    String? roomType,
  }) {
    return _requests.where((r) {
      if (city != null && city != 'Any' && r.preferredCity != 'Any' && r.preferredCity != city) return false;
      if (major != null && major != 'Any' && r.preferredMajor != 'Any' && r.preferredMajor != major) return false;
      if (smokingPreference != null && smokingPreference != 'No Preference' && r.smokingPreference != 'No Preference' && r.smokingPreference != smokingPreference) return false;
      if (sleepSchedule != null && sleepSchedule != 'Flexible' && r.sleepSchedule != 'Flexible' && r.sleepSchedule != sleepSchedule) return false;
      if (studyHabits != null && studyHabits != 'Moderate' && r.studyHabits != studyHabits) return false;
      if (roomType != null && roomType != 'Any' && r.roomType != roomType) return false;
      return r.isActive; // Assuming your model has this field
    }).toList();
  }
}