import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';
import 'dart:html' as html;

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Initialize messaging
  Future<void> initializeMessaging() async {
    try {
      // Request permission
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('User granted permission');
        
        // Get FCM token
        String? token = await _messaging.getToken(
          vapidKey: 'BODNwsxmAloQVpwuRb25R08974ndC0LtL98A-ooPLsHGw0EkzvlhWhBcoT-wjFU9BkO_0m2l7wZwUyN_WJh7HNc',
        );
        
        if (token != null) {
          await _saveFCMToken(token);
          print('FCM Token saved: $token');
        }

        // Listen for token refresh
        _messaging.onTokenRefresh.listen((newToken) {
          _saveFCMToken(newToken);
        });

        // Background messages are handled in main.dart

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          print('Got a message whilst in the foreground!');
          print('Message data: ${message.data}');

          if (message.notification != null) {
            print('Message also contained a notification: ${message.notification}');
            _showLocalNotification(message.notification!);
          }
        });
      } else {
        print('User declined or has not accepted permission');
      }
    } catch (e) {
      print('Error initializing messaging: $e');
    }
  }

  // Show local notification (for web)
  void _showLocalNotification(RemoteNotification notification) {
    try {
      // For web, we can use the browser's notification API
      if (notification.title != null && notification.body != null) {
        html.Notification.requestPermission().then((permission) {
          if (permission == 'granted') {
            html.Notification(notification.title!, body: notification.body);
          }
        });
      }
    } catch (e) {
      print('Error showing local notification: $e');
    }
  }

  // Save FCM token to user document
  Future<void> _saveFCMToken(String token) async {
    if (currentUser != null) {
      await _firestore.collection('users').doc(currentUser!.uid).update({
        'fcmToken': token,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
  }

  // Create or get chat room between two users
  Future<String> createOrGetChatRoom(String otherUserId) async {
    if (currentUser == null) throw Exception('User not authenticated');

    String currentUserId = currentUser!.uid;
    
    // Create a unique chat room ID (sorted to ensure consistency)
    List<String> userIds = [currentUserId, otherUserId];
    userIds.sort();
    String chatRoomId = userIds.join('_');

    // Check if chat room exists
    DocumentSnapshot chatRoomDoc = await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .get();

    if (!chatRoomDoc.exists) {
      // Create new chat room
      await _firestore.collection('chatRooms').doc(chatRoomId).set({
        'participants': [currentUserId, otherUserId],
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'unreadCount': {
          currentUserId: 0,
          otherUserId: 0,
        },
      });
    }

    return chatRoomId;
  }

  // Create a chat room with specified participants (for testing)
  Future<String> createChatRoom({required List<String> participants}) async {
    if (currentUser == null) throw Exception('User not authenticated');

    // Create a unique chat room ID
    List<String> sortedParticipants = List.from(participants)..sort();
    String chatRoomId = sortedParticipants.join('_');

    // Create new chat room
    await _firestore.collection('chatRooms').doc(chatRoomId).set({
      'participants': participants,
      'lastMessage': 'Test message',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'unreadCount': Map.fromIterable(participants, key: (p) => p, value: (p) => 0),
    });

    return chatRoomId;
  }

  // Send message
  Future<void> sendMessage(String chatRoomId, String message) async {
    if (currentUser == null) throw Exception('User not authenticated');

    String currentUserId = currentUser!.uid;
    String currentUserEmail = currentUser!.email ?? 'Unknown';

    // Add message to chat room
    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .add({
      'senderId': currentUserId,
      'senderEmail': currentUserEmail,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // Update chat room with last message
    await _firestore.collection('chatRooms').doc(chatRoomId).update({
      'lastMessage': message,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'lastSenderId': currentUserId,
    });

    // Send push notification to other user
    await _sendPushNotification(chatRoomId, message, currentUserEmail);
  }

  // Send push notification
  Future<void> _sendPushNotification(
      String chatRoomId, String message, String senderEmail) async {
    try {
      // Get chat room participants
      DocumentSnapshot chatRoomDoc = await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .get();

      if (chatRoomDoc.exists) {
        Map<String, dynamic> data = chatRoomDoc.data() as Map<String, dynamic>;
        List<String> participants = List<String>.from(data['participants']);

        // Find the other participant
        String otherUserId = participants.firstWhere(
          (id) => id != currentUser!.uid,
          orElse: () => '',
        );

        if (otherUserId.isNotEmpty) {
          // Get other user's FCM token
          DocumentSnapshot userDoc = await _firestore
              .collection('users')
              .doc(otherUserId)
              .get();

          if (userDoc.exists) {
            Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
            String? fcmToken = userData['fcmToken'];

            if (fcmToken != null) {
              // Send notification via Cloud Function or HTTP request
              await _sendNotificationViaHTTP(fcmToken, senderEmail, message);
            }
          }
        }
      }
    } catch (e) {
      print('Error sending push notification: $e');
    }
  }

  // Send notification via HTTP (you can replace this with Cloud Functions)
  Future<void> _sendNotificationViaHTTP(
      String fcmToken, String senderEmail, String message) async {
    try {
      // This is a simplified version. In production, use Firebase Cloud Functions
      // or a server to send notifications securely
      print('Sending notification to token: $fcmToken');
      print('From: $senderEmail, Message: $message');
      
      // For now, we'll just log the notification
      // In a real implementation, you would send an HTTP request to FCM
      // with the proper authentication and payload
      
      // Example of what the HTTP request would look like:
      /*
      final response = await http.post(
        Uri.parse('https://fcm.googleapis.com/fcm/send'),
        headers: {
          'Authorization': 'key=YOUR_SERVER_KEY',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'to': fcmToken,
          'notification': {
            'title': 'New message from $senderEmail',
            'body': message,
            'icon': '/icons/Icon-192.png',
          },
          'data': {
            'chatRoomId': chatRoomId,
            'senderEmail': senderEmail,
          },
        }),
      );
      */
    } catch (e) {
      print('Error sending notification via HTTP: $e');
    }
  }

  // Get messages stream for a chat room
  Stream<QuerySnapshot> getMessagesStream(String chatRoomId) {
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }

  // Get user's chat rooms
  Stream<QuerySnapshot> getUserChatRooms() {
    if (currentUser == null) {
      print('ChatService: getUserChatRooms - No current user');
      return Stream.empty();
    }

    print('ChatService: getUserChatRooms - Current user ID: ${currentUser!.uid}');
    
    // For now, use the simpler query without orderBy to avoid index issues
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: currentUser!.uid)
        .snapshots()
        .handleError((error) {
          print('ChatService: Error in getUserChatRooms stream: $error');
          throw error;
        });
  }

  // Debug method to check all chat rooms
  Future<void> debugChatRooms() async {
    try {
      final snapshot = await _firestore.collection('chatRooms').get();
      print('ChatService: Total chat rooms in database: ${snapshot.docs.length}');
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        print('ChatService: Chat room ${doc.id}: ${data}');
      }
    } catch (e) {
      print('ChatService: Error debugging chat rooms: $e');
    }
  }

  // Debug method to check all users
  Future<void> debugUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      print('ChatService: Total users in database: ${snapshot.docs.length}');
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        print('ChatService: User ${doc.id}: ${data}');
      }
    } catch (e) {
      print('ChatService: Error debugging users: $e');
    }
  }

  // Test method to check Firestore access
  Future<void> testFirestoreAccess() async {
    try {
      print('ChatService: Testing Firestore access...');
      
      // Test basic write
      final testDoc = await _firestore.collection('test').doc('test').set({
        'timestamp': FieldValue.serverTimestamp(),
        'test': true,
      });
      print('ChatService: Test write successful');
      
      // Test basic read
      final testRead = await _firestore.collection('test').doc('test').get();
      print('ChatService: Test read successful: ${testRead.data()}');
      
      // Clean up
      await _firestore.collection('test').doc('test').delete();
      print('ChatService: Test cleanup successful');
      
    } catch (e) {
      print('ChatService: Firestore access test failed: $e');
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatRoomId) async {
    if (currentUser == null) return;

    String currentUserId = currentUser!.uid;

    // Get unread messages
    QuerySnapshot unreadMessages = await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .where('senderId', isNotEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    // Mark them as read
    for (DocumentSnapshot doc in unreadMessages.docs) {
      await doc.reference.update({'isRead': true});
    }

    // Reset unread count for current user
    await _firestore.collection('chatRooms').doc(chatRoomId).update({
      'unreadCount.$currentUserId': 0,
    });
  }

  // Get unread message count for a chat room
  Stream<int> getUnreadCount(String chatRoomId) {
    if (currentUser == null) return Stream.value(0);

    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .where('senderId', isNotEqualTo: currentUser!.uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Get user info for chat
  Future<Map<String, dynamic>?> getUserInfo(String userId) async {
    print('ChatService: Getting user info for userId: $userId');
    
    if (userId.isEmpty) {
      print('ChatService: UserId is empty, returning null');
      return null;
    }
    
    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      print('ChatService: User document exists: ${userDoc.exists}');
      
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        print('ChatService: User data: $userData');
        return userData;
      } else {
        print('ChatService: User document does not exist for ID: $userId');
        return null;
      }
    } catch (e) {
      print('ChatService: Error getting user info: $e');
      return null;
    }
  }

  // Delete message
  Future<void> deleteMessage(String chatRoomId, String messageId) async {
    if (currentUser == null) return;

    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  // Delete chat room
  Future<void> deleteChatRoom(String chatRoomId) async {
    if (currentUser == null) return;

    // Delete all messages
    QuerySnapshot messages = await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .get();

    for (DocumentSnapshot doc in messages.docs) {
      await doc.reference.delete();
    }

    // Delete chat room
    await _firestore.collection('chatRooms').doc(chatRoomId).delete();
  }
}
