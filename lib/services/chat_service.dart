import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dormlink/models/chat_message_model.dart';
import 'package:uuid/uuid.dart';

class ChatService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  List<ChatConversation> _conversations = [];
  bool _isLoading = false;

  List<ChatConversation> get conversations => _conversations;
  bool get isLoading => _isLoading;

  // Initialize: Listen to conversations where I am a participant
  Future<void> init(String currentUserId) async {
    _isLoading = true;
    notifyListeners();

    // Real-time listener for conversations list
    _db.collection('conversations')
       .where('participantIds', arrayContains: currentUserId)
       .orderBy('lastMessageAt', descending: true)
       .snapshots()
       .listen((snapshot) {
         
      _conversations = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Ensure ID is captured
        return ChatConversation.fromJson(data);
      }).toList();
      
      _isLoading = false;
      notifyListeners();
    });
  }

  // Get messages for a specific chat (Real-time Stream)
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

  Future<ChatConversation> getOrCreateConversation(
    String currentUserId, 
    String currentUserName,
    String otherUserId, 
    String otherUserName,
  ) async {
    // 1. Check if conversation already exists locally in our list
    final existing = _conversations.firstWhere(
      (c) => c.participantIds.contains(otherUserId),
      orElse: () => ChatConversation(id: '', participantIds: [], participantNames: [], lastMessage: '', lastMessageAt: DateTime.now(), createdAt: DateTime.now()), // Empty placeholder
    );

    if (existing.id.isNotEmpty) return existing;

    // 2. If not, create new one in Firestore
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

    // 1. Add message to subcollection
    await _db.collection('conversations').doc(conversationId).collection('messages').add({
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
      'sentAt': timestamp.toIso8601String(), // Or use FieldValue.serverTimestamp()
    });

    // 2. Update the parent conversation "lastMessage" field
    await _db.collection('conversations').doc(conversationId).update({
      'lastMessage': content,
      'lastMessageAt': timestamp.toIso8601String(),
    });
  }
}