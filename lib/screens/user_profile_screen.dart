import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';
import 'chat_room_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  final String requestId;

  UserProfileScreen({
    required this.userId,
    required this.requestId,
  });

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final ChatService _chatService = ChatService();
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;
  bool _requestAccepted = false;
  String? _chatRoomId;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      if (widget.userId.isEmpty) {
        throw Exception('User ID is empty');
      }
      if (widget.requestId.isEmpty) {
        throw Exception('Request ID is empty');
      }

      print('Loading profile for userId: ${widget.userId}');
      print('Loading request for requestId: ${widget.requestId}');

      final profile = await _chatService.getUserInfo(widget.userId);

      // Check if request is already accepted
      final requestDoc = await FirebaseFirestore.instance
          .collection('walking_requests')
          .doc(widget.requestId)
          .get();

      bool isAlreadyAccepted = false;
      String? existingChatRoomId;

      if (requestDoc.exists) {
        final requestData = requestDoc.data() as Map<String, dynamic>;
        isAlreadyAccepted = requestData['status'] == 'completed';

        if (isAlreadyAccepted) {
          // Get existing chat room ID
          final currentUserId = FirebaseAuth.instance.currentUser?.uid;
          if (currentUserId != null) {
            final chatRoomId = [currentUserId, widget.userId]..sort();
            existingChatRoomId = chatRoomId.join('_');
          }
        }
      }

      setState(() {
        _userProfile = profile;
        _isLoading = false;
        _requestAccepted = isAlreadyAccepted;
        _chatRoomId = existingChatRoomId;
      });
    } catch (e) {
      print('Error in _loadUserProfile: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          'User Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : _userProfile == null
              ? _buildErrorState()
              : _buildProfileContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'Profile not found',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'The user profile could not be loaded',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent() {
    final name = _userProfile!['name'] ?? 'Unknown';
    final email = _userProfile!['email'] ?? 'No email';
    final job = _userProfile!['job'] ?? 'No job info';
    final address = _userProfile!['address'] ?? 'No address';
    final gender = _userProfile!['gender'] ?? 'Not specified';

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[800]!, width: 1),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue[300],
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_userProfile?['isVerified'] == true) ? Colors.green[600] : Colors.orange[600],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    (_userProfile?['isVerified'] == true) ? 'Verified User' : 'Not Verified',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Profile Details
          Text(
            'Profile Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),

          _buildInfoCard('Job', job, Icons.work),
          _buildInfoCard('Address', address, Icons.location_on),
          _buildInfoCard('Gender', gender, Icons.person_outline),

          SizedBox(height: 32),

          // Action Buttons
          if (!_requestAccepted) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _acceptRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Complete Walking Request',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
          ] else ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[600]!.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[600]!, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[600], size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Request Completed',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
          ],

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _startChat,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _requestAccepted ? 'Continue Chat' : 'Start Chat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[600]!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue[300], size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptRequest() async {
    try {
      print('Starting request completion for requestId: ${widget.requestId}');
      
      final chatRoomId = await _chatService.createOrGetChatRoom(widget.userId);

      // Update request status
      await FirebaseFirestore.instance
          .collection('walking_requests')
          .doc(widget.requestId)
          .update({
        'status': 'completed',
        'acceptedBy': FirebaseAuth.instance.currentUser?.uid,
        'acceptedByEmail': FirebaseAuth.instance.currentUser?.email,
        'acceptedAt': FieldValue.serverTimestamp(),
        'completedAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(), // Force update
      });

      print('Request status updated to completed in Firestore');
      
      // Update both users' completed requests count
      await _updateUserCompletedCount();
      await _updateRequestCreatorCompletedCount();
      
      // Force a Firestore refresh by reading the document
      await FirebaseFirestore.instance
          .collection('walking_requests')
          .doc(widget.requestId)
          .get();

      // Update state to show chat button
      setState(() {
        _requestAccepted = true;
        _chatRoomId = chatRoomId;
      });

      // Force a rebuild to ensure UI updates
      if (mounted) {
        setState(() {});
      }

      // Wait a moment for Firestore to propagate the change
      await Future.delayed(Duration(milliseconds: 500));

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Request completed! Completed count should update automatically.'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      print('Error completing request: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error completing request: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }



  void _startChat() {
    if (_chatRoomId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatRoomScreen(
            chatRoomId: _chatRoomId,
            otherUserId: widget.userId,
            otherUserName: _userProfile!['name'] ?? _userProfile!['email'] ?? 'Unknown',
          ),
        ),
      );
    } else {
      // Create new chat room
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatRoomScreen(
            otherUserId: widget.userId,
            otherUserName: _userProfile!['name'] ?? _userProfile!['email'] ?? 'Unknown',
          ),
        ),
      );
    }
  }

  // Update user's completed requests count (requests they accepted)
  Future<void> _updateUserCompletedCount() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      // Get current user's completed requests count (requests they accepted)
      final completedRequestsSnapshot = await FirebaseFirestore.instance
          .collection('walking_requests')
          .where('acceptedBy', isEqualTo: currentUser.uid)
          .where('status', isEqualTo: 'completed')
          .get();

      final completedCount = completedRequestsSnapshot.docs.length;
      print('User accepted requests count: $completedCount');

      // Update user document with accepted completed count
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
        'acceptedCompletedCount': completedCount,
        'lastAcceptedUpdate': FieldValue.serverTimestamp(),
      });

      print('User accepted completed count updated in Firestore');
    } catch (e) {
      print('Error updating user accepted completed count: $e');
    }
  }

  // Update request creator's completed requests count (requests they created)
  Future<void> _updateRequestCreatorCompletedCount() async {
    try {
      // Get the request to find the creator
      final requestDoc = await FirebaseFirestore.instance
          .collection('walking_requests')
          .doc(widget.requestId)
          .get();

      if (!requestDoc.exists) return;

      final requestData = requestDoc.data() as Map<String, dynamic>;
      final creatorUserId = requestData['userId'];

      if (creatorUserId == null) return;

      // Get creator's completed requests count (requests they created)
      final creatorCompletedRequestsSnapshot = await FirebaseFirestore.instance
          .collection('walking_requests')
          .where('userId', isEqualTo: creatorUserId)
          .where('status', isEqualTo: 'completed')
          .get();

      final creatorCompletedCount = creatorCompletedRequestsSnapshot.docs.length;
      print('Request creator completed requests count: $creatorCompletedCount');

      // Update creator's document with completed count
      await FirebaseFirestore.instance
          .collection('users')
          .doc(creatorUserId)
          .update({
        'createdCompletedCount': creatorCompletedCount,
        'lastCreatedUpdate': FieldValue.serverTimestamp(),
      });

      print('Request creator completed count updated in Firestore');
    } catch (e) {
      print('Error updating request creator completed count: $e');
    }
  }
}
