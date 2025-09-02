import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_chat_service.dart';
import '../services/chat_service.dart';
import 'chat_room_screen.dart';

class AdminSupportChatScreen extends StatefulWidget {
  @override
  _AdminSupportChatScreenState createState() => _AdminSupportChatScreenState();
}

class _AdminSupportChatScreenState extends State<AdminSupportChatScreen> {
  final AdminChatService _adminChatService = AdminChatService();
  final ChatService _chatService = ChatService();

  @override
  void initState() {
    super.initState();
    _adminChatService.initializeAdminChatSystem();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          'Support Chats',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Statistics Card
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[300]!.withOpacity(0.3)),
            ),
            child: FutureBuilder<Map<String, int>>(
              future: _adminChatService.getChatStatistics(),
              builder: (context, snapshot) {
                final stats = snapshot.data ?? {'total': 0, 'active': 0, 'resolved': 0};
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Total', stats['total']!, Colors.blue[300]!),
                    _buildStatItem('Active', stats['active']!, Colors.orange[300]!),
                    _buildStatItem('Resolved', stats['resolved']!, Colors.green[300]!),
                  ],
                );
              },
            ),
          ),

          // Chat List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _adminChatService.getAdminSupportChats(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[300], size: 64),
                        SizedBox(height: 16),
                        Text(
                          'Error loading chats',
                          style: TextStyle(color: Colors.red[300], fontSize: 18),
                        ),
                        Text(
                          'Error: ${snapshot.error}',
                          style: TextStyle(color: Colors.grey[400], fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: Colors.blue[300]),
                  );
                }

                final chatRooms = snapshot.data?.docs ?? [];

                if (chatRooms.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.support_agent,
                          color: Colors.grey[400],
                          size: 80,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'No support chats yet',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Users will appear here when they start a chat',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: chatRooms.length,
                  itemBuilder: (context, index) {
                    final chatRoom = chatRooms[index].data() as Map<String, dynamic>;
                    final chatRoomId = chatRooms[index].id;
                    
                    return _buildChatTile(chatRoom, chatRoomId);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildChatTile(Map<String, dynamic> chatRoom, String chatRoomId) {
    List<String> participants = List<String>.from(chatRoom['participants']);
    String userId = participants.firstWhere(
      (id) => id != 'admin_support_001',
      orElse: () => '',
    );

    final isResolved = chatRoom['status'] == 'resolved';
    final hasUnreadMessages = chatRoom['lastSenderId'] != 'admin_support_001';

    return FutureBuilder<Map<String, dynamic>?>(
      future: _chatService.getUserInfo(userId),
      builder: (context, userSnapshot) {
        String userName = 'Unknown User';
        String userEmail = 'unknown@email.com';

        if (userSnapshot.hasData && userSnapshot.data != null) {
          userName = userSnapshot.data!['name'] ?? userSnapshot.data!['email'] ?? 'Unknown User';
          userEmail = userSnapshot.data!['email'] ?? 'unknown@email.com';
        } else if (userId.isNotEmpty) {
          userName = 'User $userId';
          userEmail = '$userId@unknown.com';
        }

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isResolved 
                  ? Colors.green[300]!.withOpacity(0.3)
                  : hasUnreadMessages 
                      ? Colors.orange[300]!.withOpacity(0.5)
                      : Colors.grey[800]!,
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Stack(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: isResolved ? Colors.green[300] : Colors.blue[300],
                  child: Icon(Icons.person, color: Colors.white, size: 24),
                ),
                if (hasUnreadMessages && !isResolved)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.red[600],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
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
                if (isResolved)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Resolved',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  userEmail,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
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
                    otherUserId: userId,
                    otherUserName: userName,
                  ),
                ),
              );
            },
            trailing: PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Colors.grey[400]),
              color: const Color(0xFF2A2A2A),
              onSelected: (value) async {
                if (value == 'resolve') {
                  await _adminChatService.markChatAsResolved(chatRoomId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Chat marked as resolved'),
                      backgroundColor: Colors.green[600],
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                if (!isResolved)
                  PopupMenuItem<String>(
                    value: 'resolve',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[300]),
                        SizedBox(width: 8),
                        Text(
                          'Mark as Resolved',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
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
}



