import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create admin support user if it doesn't exist
  Future<void> ensureAdminSupportUserExists() async {
    const String adminUserId = 'admin_support_001';
    
    try {
      DocumentSnapshot adminDoc = await _firestore
          .collection('users')
          .doc(adminUserId)
          .get();

      if (!adminDoc.exists) {
        await _firestore.collection('users').doc(adminUserId).set({
          'name': 'Admin Support',
          'email': 'admin@womengo.com',
          'isAdmin': true,
          'role': 'admin',
          'userType': 'Admin',
          'isVerified': true,
          'phone': '+1 (555) 123-4567',
          'createdAt': FieldValue.serverTimestamp(),
          'lastSeen': FieldValue.serverTimestamp(),
          'isOnline': true,
          'fcmToken': '', // Can be updated when admin logs in
        });
        print('AdminChatService: Created admin support user');
      } else {
        print('AdminChatService: Admin support user already exists');
      }
    } catch (e) {
      print('AdminChatService: Error ensuring admin support user exists: $e');
    }
  }

  // Get admin support chat rooms (for admin panel)
  Stream<QuerySnapshot> getAdminSupportChats() {
    const String adminUserId = 'admin_support_001';
    
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: adminUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // Send message as admin
  Future<void> sendAdminMessage(String chatRoomId, String message) async {
    const String adminUserId = 'admin_support_001';
    const String adminEmail = 'admin@womengo.com';

    try {
      // Add message to chat room
      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .add({
        'senderId': adminUserId,
        'senderEmail': adminEmail,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'isAdmin': true,
      });

      // Update chat room with last message
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': adminUserId,
      });

      print('AdminChatService: Admin message sent successfully');
    } catch (e) {
      print('AdminChatService: Error sending admin message: $e');
      throw e;
    }
  }

  // Mark chat as resolved
  Future<void> markChatAsResolved(String chatRoomId) async {
    try {
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'status': 'resolved',
        'resolvedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('AdminChatService: Error marking chat as resolved: $e');
      throw e;
    }
  }

  // Get unresolved support chats count
  Stream<int> getUnresolvedChatsCount() {
    const String adminUserId = 'admin_support_001';
    
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: adminUserId)
        .where('status', isNotEqualTo: 'resolved')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Initialize admin chat system
  Future<void> initializeAdminChatSystem() async {
    await ensureAdminSupportUserExists();
  }

  // Get chat statistics
  Future<Map<String, int>> getChatStatistics() async {
    const String adminUserId = 'admin_support_001';
    
    try {
      // Total chats
      final totalChatsSnapshot = await _firestore
          .collection('chatRooms')
          .where('participants', arrayContains: adminUserId)
          .get();

      // Active chats (not resolved)
      final activeChatsSnapshot = await _firestore
          .collection('chatRooms')
          .where('participants', arrayContains: adminUserId)
          .where('status', isNotEqualTo: 'resolved')
          .get();

      // Resolved chats
      final resolvedChatsSnapshot = await _firestore
          .collection('chatRooms')
          .where('participants', arrayContains: adminUserId)
          .where('status', isEqualTo: 'resolved')
          .get();

      return {
        'total': totalChatsSnapshot.docs.length,
        'active': activeChatsSnapshot.docs.length,
        'resolved': resolvedChatsSnapshot.docs.length,
      };
    } catch (e) {
      print('AdminChatService: Error getting chat statistics: $e');
      return {
        'total': 0,
        'active': 0,
        'resolved': 0,
      };
    }
  }
}



