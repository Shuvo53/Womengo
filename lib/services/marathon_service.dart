import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/marathon.dart';

class MarathonService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new marathon
  Future<String> createMarathon(Marathon marathon) async {
    try {
      final docRef = await _firestore.collection('marathons').add(marathon.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create marathon: $e');
    }
  }

  // Get all marathons
  Future<List<Marathon>> getAllMarathons() async {
    try {
      final querySnapshot = await _firestore
          .collection('marathons')
          .orderBy('date', descending: false)
          .get();

      return querySnapshot.docs
          .map((doc) => Marathon.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch marathons: $e');
    }
  }

  // Get upcoming marathons
  Future<List<Marathon>> getUpcomingMarathons() async {
    try {
      print('MarathonService: Getting upcoming marathons...');
      final now = DateTime.now();
      print('MarathonService: Current time: $now');
      
      // Try a simpler query first - just get all marathons and filter in code
      final querySnapshot = await _firestore
          .collection('marathons')
          .orderBy('date', descending: false)
          .get();

      print('MarathonService: Found ${querySnapshot.docs.length} documents');
      
      final allMarathons = querySnapshot.docs
          .map((doc) => Marathon.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      
      // Filter for upcoming marathons in code
      final upcomingMarathons = allMarathons.where((marathon) {
        return marathon.date.isAfter(now) && marathon.status == 'upcoming';
      }).toList();
      
      print('MarathonService: Found ${upcomingMarathons.length} upcoming marathons');
      return upcomingMarathons;
    } catch (e) {
      print('MarathonService: Error fetching upcoming marathons: $e');
      throw Exception('Failed to fetch upcoming marathons: $e');
    }
  }

  // Get marathons by organizer
  Future<List<Marathon>> getMarathonsByOrganizer(String organizerId) async {
    try {
      final querySnapshot = await _firestore
          .collection('marathons')
          .where('organizerId', isEqualTo: organizerId)
          .orderBy('date', descending: false)
          .get();

      return querySnapshot.docs
          .map((doc) => Marathon.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch organizer marathons: $e');
    }
  }

  // Get marathons user has joined
  Future<List<Marathon>> getJoinedMarathons(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('marathons')
          .where('participants', arrayContains: userId)
          .orderBy('date', descending: false)
          .get();

      return querySnapshot.docs
          .map((doc) => Marathon.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch joined marathons: $e');
    }
  }

  // Join a marathon
  Future<void> joinMarathon(String marathonId, String userId) async {
    try {
      final marathonRef = _firestore.collection('marathons').doc(marathonId);
      
      await _firestore.runTransaction((transaction) async {
        final marathonDoc = await transaction.get(marathonRef);
        
        if (!marathonDoc.exists) {
          throw Exception('Marathon not found');
        }

        final marathon = Marathon.fromMap({...marathonDoc.data()!, 'id': marathonDoc.id});
        
        if (marathon.participants.contains(userId)) {
          throw Exception('Already joined this marathon');
        }

        if (marathon.currentParticipants >= marathon.maxParticipants) {
          throw Exception('Marathon is full');
        }

        if (marathon.date.isBefore(DateTime.now())) {
          throw Exception('Marathon has already started');
        }

        final updatedParticipants = List<String>.from(marathon.participants)..add(userId);
        
        transaction.update(marathonRef, {
          'participants': updatedParticipants,
          'currentParticipants': marathon.currentParticipants + 1,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      });
    } catch (e) {
      throw Exception('Failed to join marathon: $e');
    }
  }

  // Leave a marathon
  Future<void> leaveMarathon(String marathonId, String userId) async {
    try {
      final marathonRef = _firestore.collection('marathons').doc(marathonId);
      
      await _firestore.runTransaction((transaction) async {
        final marathonDoc = await transaction.get(marathonRef);
        
        if (!marathonDoc.exists) {
          throw Exception('Marathon not found');
        }

        final marathon = Marathon.fromMap({...marathonDoc.data()!, 'id': marathonDoc.id});
        
        if (!marathon.participants.contains(userId)) {
          throw Exception('Not joined this marathon');
        }

        final updatedParticipants = List<String>.from(marathon.participants)..remove(userId);
        
        transaction.update(marathonRef, {
          'participants': updatedParticipants,
          'currentParticipants': marathon.currentParticipants - 1,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      });
    } catch (e) {
      throw Exception('Failed to leave marathon: $e');
    }
  }

  // Update marathon status
  Future<void> updateMarathonStatus(String marathonId, String status) async {
    try {
      await _firestore.collection('marathons').doc(marathonId).update({
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update marathon status: $e');
    }
  }

  // Delete marathon (only by organizer)
  Future<void> deleteMarathon(String marathonId, String organizerId) async {
    try {
      final marathonDoc = await _firestore.collection('marathons').doc(marathonId).get();
      
      if (!marathonDoc.exists) {
        throw Exception('Marathon not found');
      }

      final marathon = Marathon.fromMap({...marathonDoc.data()!, 'id': marathonDoc.id});
      
      if (marathon.organizerId != organizerId) {
        throw Exception('Only the organizer can delete this marathon');
      }

      await _firestore.collection('marathons').doc(marathonId).delete();
    } catch (e) {
      throw Exception('Failed to delete marathon: $e');
    }
  }

  // Get marathon by ID
  Future<Marathon?> getMarathonById(String marathonId) async {
    try {
      final doc = await _firestore.collection('marathons').doc(marathonId).get();
      
      if (!doc.exists) {
        return null;
      }

      return Marathon.fromMap({...doc.data()!, 'id': doc.id});
    } catch (e) {
      throw Exception('Failed to fetch marathon: $e');
    }
  }

  // Check if user has joined a marathon
  Future<bool> hasUserJoinedMarathon(String marathonId, String userId) async {
    try {
      final marathon = await getMarathonById(marathonId);
      return marathon?.participants.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get participant details
  Future<List<Map<String, dynamic>>> getParticipantDetails(List<String> participantIds) async {
    try {
      if (participantIds.isEmpty) return [];
      
      final participantsData = <Map<String, dynamic>>[];
      
      for (String userId in participantIds) {
        try {
          final userDoc = await _firestore.collection('users').doc(userId).get();
          if (userDoc.exists) {
            final userData = userDoc.data()!;
            participantsData.add({
              'id': userId,
              'name': userData['name'] ?? 'Unknown User',
              'email': userData['email'] ?? 'No email',
              'profileImage': userData['profileImage'],
            });
          } else {
            participantsData.add({
              'id': userId,
              'name': 'Unknown User',
              'email': 'No email',
              'profileImage': null,
            });
          }
        } catch (e) {
          participantsData.add({
            'id': userId,
            'name': 'Unknown User',
            'email': 'No email',
            'profileImage': null,
          });
        }
      }
      
      return participantsData;
    } catch (e) {
      throw Exception('Failed to get participant details: $e');
    }
  }
}
