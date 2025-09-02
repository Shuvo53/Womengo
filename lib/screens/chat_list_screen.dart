import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  
  const ChatListScreen({Key? key, this.onBackToHome}) : super(key: key);
  
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  void _checkAuthentication() {
    final user = _auth.currentUser;
    print('ChatListScreen: Current user: ${user?.uid}');
    print('ChatListScreen: User email: ${user?.email}');
    print('ChatListScreen: User is authenticated: ${user != null}');
    
    // Test Firestore access
    _testFirestoreAccess();
    
    // Debug chat rooms
    _chatService.debugChatRooms();
    
    // Test Firestore access through chat service
    _chatService.testFirestoreAccess();
  }

  void _testFirestoreAccess() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final testDoc = await firestore.collection('test').doc('test').get();
      print('ChatListScreen: Firestore access test successful');
    } catch (e) {
      print('ChatListScreen: Firestore access test failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onBackToHome ?? () => Navigator.pop(context),
        ),
        title: Text(
          'Messages',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white),
            onPressed: () {
              // Implement search functionality
            },
          ),
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              _showOptionsMenu();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _chatService.getUserChatRooms(),
        builder: (context, snapshot) {
          print('ChatListScreen: StreamBuilder state: ${snapshot.connectionState}');
          print('ChatListScreen: StreamBuilder hasError: ${snapshot.hasError}');
          print('ChatListScreen: StreamBuilder error: ${snapshot.error}');
          print('ChatListScreen: StreamBuilder data: ${snapshot.data?.docs.length ?? 0} docs');
          
          if (snapshot.hasError) {
            print('ChatListScreen: StreamBuilder error: ${snapshot.error}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red[300],
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Error loading chats',
                    style: TextStyle(color: Colors.red[300], fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please check your connection and try again',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Error: ${snapshot.error}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        // This will rebuild the StreamBuilder
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final chatRooms = snapshot.data?.docs ?? [];

          if (chatRooms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.grey[400],
                    size: 80,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'No conversations yet',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start chatting with other users',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to users list or create new chat
                      _showNewChatDialog();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Start New Chat',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _createTestChatRoom();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Create Test Chat',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _chatService.debugChatRooms();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Debug Chat Rooms',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _testAuthentication();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Test Auth',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _testDirectChatRoomsAccess();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Test Direct Access',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _checkUserParticipation();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Check Participation',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _chatService.debugUsers();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Debug Users',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort chat rooms by lastMessageTime manually
          final sortedChatRooms = List<QueryDocumentSnapshot>.from(chatRooms);
          sortedChatRooms.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            final aTime = aData['lastMessageTime'] as Timestamp?;
            final bTime = bData['lastMessageTime'] as Timestamp?;
            
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            
            return bTime.compareTo(aTime); // Descending order
          });

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: sortedChatRooms.length,
            itemBuilder: (context, index) {
              final chatRoom = sortedChatRooms[index].data() as Map<String, dynamic>;
              final chatRoomId = sortedChatRooms[index].id;
              
              return _buildChatTile(chatRoom, chatRoomId);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNewChatDialog();
        },
        backgroundColor: Colors.blue[600],
        child: Icon(Icons.chat, color: Colors.white),
      ),
    );
  }

  Widget _buildChatTile(Map<String, dynamic> chatRoom, String chatRoomId) {
    List<String> participants = List<String>.from(chatRoom['participants']);
    String otherUserId = participants.firstWhere(
      (id) => id != _auth.currentUser?.uid,
      orElse: () => '',
    );

    print('ChatListScreen: Building chat tile for chatRoomId: $chatRoomId');
    print('ChatListScreen: Participants: $participants');
    print('ChatListScreen: Current user ID: ${_auth.currentUser?.uid}');
    print('ChatListScreen: Other user ID: $otherUserId');

    return FutureBuilder<Map<String, dynamic>?>(
      future: _chatService.getUserInfo(otherUserId),
      builder: (context, userSnapshot) {
        String userName = 'Unknown User';
        String userEmail = 'unknown@email.com';

        if (userSnapshot.hasData && userSnapshot.data != null) {
          userName = userSnapshot.data!['name'] ?? userSnapshot.data!['email'] ?? 'Unknown User';
          userEmail = userSnapshot.data!['email'] ?? 'unknown@email.com';
          print('ChatListScreen: Found user info - Name: $userName, Email: $userEmail');
        } else {
          print('ChatListScreen: No user info found for ID: $otherUserId');
          print('ChatListScreen: UserSnapshot hasData: ${userSnapshot.hasData}');
          print('ChatListScreen: UserSnapshot data: ${userSnapshot.data}');
          
          // Fallback: show user ID if no user info found
          if (otherUserId.isNotEmpty) {
            userName = 'User $otherUserId';
            userEmail = '$otherUserId@unknown.com';
          }
        }

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[800]!, width: 1),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: Colors.blue[300],
              child: Icon(Icons.person, color: Colors.white, size: 24),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    userName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StreamBuilder<int>(
                  stream: _chatService.getUnreadCount(chatRoomId),
                  builder: (context, unreadSnapshot) {
                    if (unreadSnapshot.hasData && unreadSnapshot.data! > 0) {
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red[600],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${unreadSnapshot.data}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }
                    return SizedBox.shrink();
                  },
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  chatRoom['lastMessage'] ?? 'No messages yet',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  _formatTimestamp(chatRoom['lastMessageTime']),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatRoomScreen(
                    chatRoomId: chatRoomId,
                    otherUserId: otherUserId,
                    otherUserName: userName,
                  ),
                ),
              );
            },
            onLongPress: () {
              _showChatOptions(chatRoomId, userName);
            },
          ),
        );
      },
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    
    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else {
      return '';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (messageDate == today) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (messageDate == today.subtract(Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _showNewChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Start New Chat',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This feature will allow you to start a new conversation with other users.',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement new chat functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('New chat feature coming soon!')),
              );
            },
            child: Text('Start', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }

  void _showChatOptions(String chatRoomId, String userName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red[300]),
              title: Text(
                'Delete Chat',
                style: TextStyle(color: Colors.red[300]),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(chatRoomId);
              },
            ),
            ListTile(
              leading: Icon(Icons.block, color: Colors.orange[300]),
              title: Text(
                'Block $userName',
                style: TextStyle(color: Colors.orange[300]),
              ),
              onTap: () {
                Navigator.pop(context);
                // Implement block user functionality
              },
            ),
            ListTile(
              leading: Icon(Icons.report, color: Colors.red[300]),
              title: Text(
                'Report $userName',
                style: TextStyle(color: Colors.red[300]),
              ),
              onTap: () {
                Navigator.pop(context);
                // Implement report user functionality
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(String chatRoomId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Delete Chat',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this chat? This action cannot be undone.',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _chatService.deleteChatRoom(chatRoomId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Chat deleted successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting chat: $e')),
                );
              }
            },
            child: Text('Delete', style: TextStyle(color: Colors.red[300])),
          ),
        ],
      ),
    );
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.settings, color: Colors.white),
              title: Text(
                'Chat Settings',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                // Implement chat settings
              },
            ),
            ListTile(
              leading: Icon(Icons.notifications, color: Colors.white),
              title: Text(
                'Notification Settings',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                // Implement notification settings
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_sweep, color: Colors.red[300]),
              title: Text(
                'Clear All Chats',
                style: TextStyle(color: Colors.red[300]),
              ),
              onTap: () {
                Navigator.pop(context);
                _showClearAllConfirmation();
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showClearAllConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Clear All Chats',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete all your conversations? This action cannot be undone.',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement clear all chats functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Clear all chats feature coming soon!')),
              );
            },
            child: Text('Clear All', style: TextStyle(color: Colors.red[300])),
          ),
        ],
      ),
    );
  }

  void _createTestChatRoom() async {
    try {
      final otherUserId = 'testUser123'; // Replace with a real user ID
      final chatRoomId = await _chatService.createChatRoom(
        participants: [
          _auth.currentUser!.uid,
          otherUserId,
        ],
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Test chat room created with ID: $chatRoomId')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating test chat room: $e')),
      );
    }
  }

  void _testAuthentication() {
    final user = _auth.currentUser;
    print('ChatListScreen: Current user: ${user?.uid}');
    print('ChatListScreen: User email: ${user?.email}');
    print('ChatListScreen: User is authenticated: ${user != null}');
    print('ChatListScreen: User is anonymous: ${user?.isAnonymous}');
    print('ChatListScreen: User provider data: ${user?.providerData}');
  }

  void _testDirectChatRoomsAccess() async {
    try {
      print('ChatListScreen: Testing direct access to chatRooms collection...');
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('chatRooms').get();
      print('ChatListScreen: Direct access successful. Found ${snapshot.docs.length} chat rooms');
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        print('ChatListScreen: Chat room ${doc.id}: ${data}');
      }
    } catch (e) {
      print('ChatListScreen: Direct access failed: $e');
    }
  }

  void _checkUserParticipation() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('ChatListScreen: No current user');
        return;
      }

      print('ChatListScreen: Checking participation for user: ${user.uid}');
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('chatRooms').get();
      
      int userChatRooms = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final participants = List<String>.from(data['participants'] ?? []);
        if (participants.contains(user.uid)) {
          userChatRooms++;
          print('ChatListScreen: User is participant in chat room: ${doc.id}');
        }
      }
      
      print('ChatListScreen: User is participant in $userChatRooms chat rooms');
      
      if (userChatRooms == 0) {
        print('ChatListScreen: User is not a participant in any chat rooms');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You are not a participant in any chat rooms')),
        );
      }
    } catch (e) {
      print('ChatListScreen: Error checking user participation: $e');
    }
  }
}
