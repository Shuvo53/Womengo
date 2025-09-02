import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save user data to the Firestore `users` collection.
  Future<void> saveUserData(String userId, String email) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'email': email,
        'location': null,
        'destination': null,
        'isLookingForPartner': false,
      });
      print('User data saved successfully');
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  /// Update the user's current location in the Firestore `users` collection.
  Future<void> updateUserLocation(
      String userId, Map<String, double> location) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'location': location,
      });
      print('Location updated successfully');
    } catch (e) {
      print('Error updating location: $e');
    }
  }

  /// Update the user's selected destination in the Firestore `users` collection.
  Future<void> updateUserDestination(
      String userId, Map<String, double> destination) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'destination': destination,
      });
      print('Destination updated successfully');
    } catch (e) {
      print('Error updating destination: $e');
    }
  }

  /// Create a partner request in the Firestore `partnerRequests` collection.
  Future<void> createPartnerRequest(String userId, Map<String, double> location,
      Map<String, double> destination) async {
    try {
      await _firestore.collection('partnerRequests').add({
        'userId': userId,
        'location': location,
        'destination': destination,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Partner request created');
    } catch (e) {
      print('Error creating partner request: $e');
    }
  }

  /// Fetch partner requests in real-time to match users.
  Stream<QuerySnapshot> getPartnerRequests() {
    try {
      return _firestore
          .collection('partnerRequests')
          .orderBy('timestamp')
          .snapshots();
    } catch (e) {
      print('Error fetching partner requests: $e');
      rethrow;
    }
  }

  /// Create a walking request with GeoPoint location data
  Future<String> createWalkingRequest({
    required String userId,
    required String from,
    required String to,
    required DateTime startTime,
    required DateTime endTime,
    GeoPoint? fromLocation,
    GeoPoint? toLocation,
  }) async {
    try {
      final docRef = await _firestore.collection('walking_requests').add({
        'userId': userId,
        'userEmail': FirebaseAuth.instance.currentUser?.email,
        'from': from,
        'to': to,
        'fromLocation': fromLocation,
        'toLocation': toLocation,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Walking request created successfully');
      return docRef.id;
    } catch (e) {
      print('Error creating walking request: $e');
      rethrow;
    }
  }

  /// Get walking requests for a specific user
  Stream<QuerySnapshot> getUserWalkingRequests(String userId) {
    try {
      return _firestore
          .collection('walking_requests')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots();
    } catch (e) {
      print('Error fetching user walking requests: $e');
      rethrow;
    }
  }

  /// Get all pending walking requests (for nearby requests)
  Stream<QuerySnapshot> getPendingWalkingRequests() {
    try {
      return _firestore
          .collection('walking_requests')
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .snapshots();
    } catch (e) {
      print('Error fetching pending walking requests: $e');
      rethrow;
    }
  }

  /// Get all walking requests as a list of maps with document IDs
  Future<List<Map<String, dynamic>>> getAllWalkingRequests() async {
    try {
      final snapshot = await _firestore
          .collection('walking_requests')
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['documentId'] = doc.id; // Add document ID to the data
        return data;
      }).toList();
    } catch (e) {
      print('Error fetching all walking requests: $e');
      rethrow;
    }
  }

  /// Get only acceptable walking requests (pending status, not created by current user)
  Future<List<Map<String, dynamic>>> getAcceptableWalkingRequests() async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        return [];
      }

      // Use simple query with only status filter to avoid composite index issues
      final snapshot = await _firestore
          .collection('walking_requests')
          .where('status', isEqualTo: 'pending')
          .get();
      
      // Filter out current user's requests and sort in client code
      final filteredRequests = snapshot.docs
          .where((doc) => doc.data()['userId'] != currentUserId)
          .map((doc) {
            final data = doc.data();
            data['documentId'] = doc.id; // Add document ID to the data
            return data;
          })
          .toList();

      // Sort by createdAt descending (newest first)
      filteredRequests.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      return filteredRequests;
    } catch (e) {
      print('Error fetching acceptable walking requests: $e');
      rethrow;
    }
  }

  /// Accept a walking request
  Future<void> acceptWalkingRequest(String requestId, String acceptedByUserId, String acceptedByEmail) async {
    try {
      await _firestore.collection('walking_requests').doc(requestId).update({
        'status': 'accepted',
        'acceptedBy': acceptedByUserId,
        'acceptedByEmail': acceptedByEmail,
        'acceptedAt': FieldValue.serverTimestamp(),
      });
      print('Walking request accepted successfully');
    } catch (e) {
      print('Error accepting walking request: $e');
      rethrow;
    }
  }
}
