import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
      String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
        email: email, password: password);
  }

  /// Create user with email and password
  Future<UserCredential> createUserWithEmailAndPassword(
      String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      final userData = userDoc.data() as Map<String, dynamic>;
      return userData['isAdmin'] == true || userData['role'] == 'admin';
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  /// Create or update admin user
  Future<void> createOrUpdateAdminUser(String userId) async {
    await _firestore.collection('users').doc(userId).set({
      'email': 'admin@gmail.com',
      'name': 'Admin User',
      'isAdmin': true,
      'role': 'admin',
      'userType': 'Admin',
      'createdAt': FieldValue.serverTimestamp(),
      'isVerified': true,
      'phone': 'Admin Phone',
      'address': 'Admin Address',
      'gender': 'Other',
      'job': 'System Administrator',
      'emergencyContact': 'Admin Emergency',
      'nid': 'ADMIN001',
    }, SetOptions(merge: true));
  }

  /// Save user data to Firestore
  Future<void> saveUserData(
      String userId, Map<String, dynamic> userData) async {
    await _firestore.collection('users').doc(userId).set(userData);
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
