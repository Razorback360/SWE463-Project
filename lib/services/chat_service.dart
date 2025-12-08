import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dormlink/models/chat_message_model.dart';

class ChatService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<ChatConversation> _conversations = [];
  bool _isLoading = false;

  List<ChatConversation> get conversations => _conversations;
  bool get isLoading => _isLoading;

  // ✅ 1. Auto-Initialize in Constructor
  ChatService() {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        // User logged in -> Start listening to chats
        _init(user.uid);
      } else {
        // User logged out -> Clear list
        _conversations = [];
        notifyListeners();
      }
    });
  }

  // ✅ 2. The Listener
  void _init(String currentUserId) {
    _isLoading = true;
    notifyListeners();

    _db.collection('conversations')
       .where('participantIds', arrayContains: currentUserId)
       .orderBy('lastMessageAt', descending: true)
       .snapshots()
       .listen((snapshot) {
         
      _conversations = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; 
        return ChatConversation.fromJson(data);
      }).toList();
      
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
       // ⚠️ CRITICAL: Watch your debug console for a link if this prints!
       debugPrint("❌ Chat Listener Error: $error");
    });
  }

  // ✅ 3. Stream Messages (UI uses this)
  Stream<List<ChatMessage>> getMessagesStream(String conversationId) {
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return ChatMessage.fromJson(data);
          }).toList();
        });
  }

  // ✅ 4. Duplicate Preventer
  Future<ChatConversation> getOrCreateConversation(
    String currentUserId, 
    String currentUserName,
    String otherUserId, 
    String otherUserName,
  ) async {
    // A. Check Local List
    try {
      final existing = _conversations.firstWhere(
        (c) => c.participantIds.contains(otherUserId),
      );
      return existing; 
    } catch (e) {
      // Not found locally, continue...
    }

    // B. Check Database Directly (Safety Net)
    final querySnapshot = await _db.collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .get();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final List<dynamic> ids = data['participantIds'];
      if (ids.contains(otherUserId)) {
        data['id'] = doc.id;
        return ChatConversation.fromJson(data);
      }
    }

    // C. Create New (Only if A and B fail)
    final docRef = _db.collection('conversations').doc();
    
    final newConversation = ChatConversation(
      id: docRef.id,
      participantIds: [currentUserId, otherUserId],
      participantNames: [currentUserName, otherUserName],
      lastMessage: '',
      lastMessageAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await docRef.set(newConversation.toJson());
    return newConversation;
  }

  Future<void> sendMessage(String conversationId, String senderId, String content) async {
    final timestamp = DateTime.now();

    await _db.collection('conversations').doc(conversationId).collection('messages').add({
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
      'sentAt': timestamp.toIso8601String(), // Saving as String is fine now (Model handles it)
    });

    await _db.collection('conversations').doc(conversationId).update({
      'lastMessage': content,
      'lastMessageAt': timestamp.toIso8601String(),
    });
  }
}