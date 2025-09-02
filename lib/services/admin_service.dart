import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if current user is admin
  Future<bool> isAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return false;

      final userData = userDoc.data() as Map<String, dynamic>;
      return userData['isAdmin'] == true || userData['role'] == 'admin';
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  /// Get platform statistics
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      // Get total users
      final usersSnapshot = await _firestore.collection('users').get();
      final totalUsers = usersSnapshot.docs.length;

      // Get active users (users who were online in the last 24 hours)
      final activeUsersSnapshot = await _firestore
          .collection('users')
          .where('lastSeen', isGreaterThan: Timestamp.fromDate(
              DateTime.now().subtract(Duration(hours: 24))))
          .get();
      final activeUsers = activeUsersSnapshot.docs.length;

      // Get pending requests
      final pendingRequestsSnapshot = await _firestore
          .collection('partnerRequests')
          .where('status', isEqualTo: 'pending')
          .get();
      final pendingRequests = pendingRequestsSnapshot.docs.length;

      // Get completed requests
      final completedRequestsSnapshot = await _firestore
          .collection('partnerRequests')
          .where('status', isEqualTo: 'completed')
          .get();
      final completedRequests = completedRequestsSnapshot.docs.length;

      // Get support tickets
      final supportTicketsSnapshot = await _firestore
          .collection('supportTickets')
          .where('status', isEqualTo: 'open')
          .get();
      final supportTickets = supportTicketsSnapshot.docs.length;

      // Get verified users
      final verifiedUsersSnapshot = await _firestore
          .collection('users')
          .where('isVerified', isEqualTo: true)
          .get();
      final verifiedUsers = verifiedUsersSnapshot.docs.length;

      return {
        'totalUsers': totalUsers,
        'activeUsers': activeUsers,
        'pendingRequests': pendingRequests,
        'completedRequests': completedRequests,
        'supportTickets': supportTickets,
        'verifiedUsers': verifiedUsers,
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {
        'totalUsers': 0,
        'activeUsers': 0,
        'pendingRequests': 0,
        'completedRequests': 0,
        'supportTickets': 0,
        'verifiedUsers': 0,
      };
    }
  }

  /// Get all users with pagination
  Future<List<Map<String, dynamic>>> getUsers({
    int limit = 20,
    DocumentSnapshot? lastDocument,
    String? searchQuery,
    String? filter,
  }) async {
    try {
      Query query = _firestore.collection('users');

      // Apply search filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.where('name', isGreaterThanOrEqualTo: searchQuery)
            .where('name', isLessThan: searchQuery + '\uf8ff');
      }

      // Apply status filter
      if (filter != null) {
        switch (filter) {
          case 'verified':
            query = query.where('isVerified', isEqualTo: true);
            break;
          case 'unverified':
            query = query.where('isVerified', isEqualTo: false);
            break;
          case 'active':
            query = query.where('lastSeen', isGreaterThan: Timestamp.fromDate(
                DateTime.now().subtract(Duration(hours: 24))));
            break;
          case 'inactive':
            query = query.where('lastSeen', isLessThan: Timestamp.fromDate(
                DateTime.now().subtract(Duration(hours: 24))));
            break;
        }
      }

      // Apply pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  /// Update user data
  Future<bool> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  /// Delete user
  Future<bool> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      return true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  /// Verify user
  Future<bool> verifyUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isVerified': true,
        'verifiedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error verifying user: $e');
      return false;
    }
  }

  /// Block/Unblock user
  Future<bool> toggleUserBlock(String userId, bool isBlocked) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isBlocked': isBlocked,
        'blockedAt': isBlocked ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error toggling user block: $e');
      return false;
    }
  }

  /// Get support tickets
  Future<List<Map<String, dynamic>>> getSupportTickets({
    String? status,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection('supportTickets');

      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting support tickets: $e');
      return [];
    }
  }

  /// Update support ticket
  Future<bool> updateSupportTicket(String ticketId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('supportTickets').doc(ticketId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating support ticket: $e');
      return false;
    }
  }

  /// Send notification to users
  Future<bool> sendNotification({
    required String title,
    required String message,
    List<String>? userIds,
    String? userType,
  }) async {
    try {
      final notificationData = {
        'title': title,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      };

      if (userIds != null) {
        // Send to specific users
        for (String userId in userIds) {
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('notifications')
              .add(notificationData);
        }
      } else if (userType != null) {
        // Send to users of specific type
        final usersSnapshot = await _firestore
            .collection('users')
            .where('userType', isEqualTo: userType)
            .get();

        for (var doc in usersSnapshot.docs) {
          await _firestore
              .collection('users')
              .doc(doc.id)
              .collection('notifications')
              .add(notificationData);
        }
      } else {
        // Send to all users
        final usersSnapshot = await _firestore.collection('users').get();

        for (var doc in usersSnapshot.docs) {
          await _firestore
              .collection('users')
              .doc(doc.id)
              .collection('notifications')
              .add(notificationData);
        }
      }

      return true;
    } catch (e) {
      print('Error sending notification: $e');
      return false;
    }
  }

  /// Get chat messages
  Stream<QuerySnapshot> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }

  /// Send chat message
  Future<bool> sendChatMessage(String chatId, String message) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
        'message': message,
        'senderId': _auth.currentUser?.uid,
        'senderName': 'Admin',
        'timestamp': FieldValue.serverTimestamp(),
        'isAdmin': true,
      });

      // Update chat status
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      return true;
    } catch (e) {
      print('Error sending chat message: $e');
      return false;
    }
  }

  /// Get active chats
  Future<List<Map<String, dynamic>>> getActiveChats() async {
    try {
      final snapshot = await _firestore
          .collection('chats')
          .where('status', isEqualTo: 'active')
          .orderBy('lastMessageTime', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting active chats: $e');
      return [];
    }
  }

  /// Export user data
  Future<List<Map<String, dynamic>>> exportUserData() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error exporting user data: $e');
      return [];
    }
  }

  /// Get system logs
  Future<List<Map<String, dynamic>>> getSystemLogs({
    int limit = 100,
    String? level,
  }) async {
    try {
      Query query = _firestore.collection('systemLogs');

      if (level != null) {
        query = query.where('level', isEqualTo: level);
      }

      query = query.orderBy('timestamp', descending: true).limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting system logs: $e');
      return [];
    }
  }

  /// Add system log
  Future<bool> addSystemLog(String message, String level) async {
    try {
      await _firestore.collection('systemLogs').add({
        'message': message,
        'level': level,
        'timestamp': FieldValue.serverTimestamp(),
        'adminId': _auth.currentUser?.uid,
      });
      return true;
    } catch (e) {
      print('Error adding system log: $e');
      return false;
    }
  }

  /// Save admin settings
  Future<bool> saveAdminSettings(String category, Map<String, dynamic> settings) async {
    try {
      await _firestore
          .collection('adminSettings')
          .doc(category)
          .set({
            ...settings,
            'updatedAt': FieldValue.serverTimestamp(),
            'updatedBy': _auth.currentUser?.uid,
          }, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error saving admin settings: $e');
      return false;
    }
  }

  /// Get admin settings
  Future<Map<String, dynamic>> getAdminSettings(String category) async {
    try {
      final doc = await _firestore
          .collection('adminSettings')
          .doc(category)
          .get();
      
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      print('Error getting admin settings: $e');
      return {};
    }
  }

  /// Create backup
  Future<bool> createBackup(Map<String, dynamic> options) async {
    try {
      // Export all collections based on options
      Map<String, dynamic> backupData = {};
      
      if (options['includeUserData'] == true) {
        final usersSnapshot = await _firestore.collection('users').get();
        backupData['users'] = usersSnapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        }).toList();
      }

      if (options['includeSystemLogs'] == true) {
        final logsSnapshot = await _firestore.collection('systemLogs').get();
        backupData['systemLogs'] = logsSnapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        }).toList();
      }

      // Save backup to Firestore
      await _firestore.collection('backups').add({
        'data': backupData,
        'options': options,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser?.uid,
        'type': 'manual',
      });

      return true;
    } catch (e) {
      print('Error creating backup: $e');
      return false;
    }
  }

  /// Delete all data (dangerous operation)
  Future<bool> deleteAllData() async {
    try {
      // Delete all collections
      final collections = ['users', 'partnerRequests', 'supportTickets', 'chats', 'systemLogs'];
      
      for (String collection in collections) {
        final snapshot = await _firestore.collection(collection).get();
        for (QueryDocumentSnapshot doc in snapshot.docs) {
          await doc.reference.delete();
        }
      }

      // Log the action
      await addSystemLog('All data deleted by admin', 'critical');
      
      return true;
    } catch (e) {
      print('Error deleting all data: $e');
      return false;
    }
  }

  /// Reset admin settings to defaults
  Future<bool> resetAdminSettings() async {
    try {
      // Delete all admin settings
      final settingsSnapshot = await _firestore.collection('adminSettings').get();
      for (QueryDocumentSnapshot doc in settingsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Log the action
      await addSystemLog('Admin settings reset to defaults', 'info');
      
      return true;
    } catch (e) {
      print('Error resetting admin settings: $e');
      return false;
    }
  }

  /// Get all backups
  Future<List<Map<String, dynamic>>> getBackups({int limit = 20}) async {
    try {
      final snapshot = await _firestore
          .collection('backups')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting backups: $e');
      return [];
    }
  }

  /// Send bulk notification
  Future<bool> sendBulkNotification({
    required String title,
    required String message,
    String? targetUserType,
    List<String>? specificUserIds,
  }) async {
    try {
      Query query = _firestore.collection('users');
      
      if (targetUserType != null) {
        query = query.where('userType', isEqualTo: targetUserType);
      }

      if (specificUserIds != null && specificUserIds.isNotEmpty) {
        query = query.where(FieldPath.documentId, whereIn: specificUserIds);
      }

      final usersSnapshot = await query.get();
      
      for (var userDoc in usersSnapshot.docs) {
        await _firestore
            .collection('users')
            .doc(userDoc.id)
            .collection('notifications')
            .add({
          'title': title,
          'message': message,
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
          'type': 'admin_broadcast',
        });
      }

      // Log the action
      await addSystemLog('Bulk notification sent to ${usersSnapshot.docs.length} users', 'info');
      
      return true;
    } catch (e) {
      print('Error sending bulk notification: $e');
      return false;
    }
  }

  /// Get current admin's phone number
  Future<String?> getAdminPhoneNumber() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return null;

      final userData = userDoc.data() as Map<String, dynamic>;
      
      // Try to get phone number, fallback to emergency contact
      return userData['phone'] ?? userData['emergencyContact'];
    } catch (e) {
      print('Error getting admin phone number: $e');
      return null;
    }
  }

  /// Update admin phone number
  Future<bool> updateAdminPhoneNumber(String phoneNumber) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore.collection('users').doc(user.uid).update({
        'phone': phoneNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await addSystemLog('Admin phone number updated', 'info');
      return true;
    } catch (e) {
      print('Error updating admin phone number: $e');
      return false;
    }
  }
} 