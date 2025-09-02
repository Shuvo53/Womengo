import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_chat_service.dart';
import '../services/chat_service.dart';

class AdminChatWidget extends StatefulWidget {
  @override
  _AdminChatWidgetState createState() => _AdminChatWidgetState();
}

class _AdminChatWidgetState extends State<AdminChatWidget> {
  final AdminChatService _adminChatService = AdminChatService();
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  String? _selectedChatId;
  String? _selectedChatUserName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActiveChats();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadActiveChats() async {
    try {
      // Initialize the admin chat system
      await _adminChatService.initializeAdminChatSystem();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading active chats: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _selectedChatId == null) {
      return;
    }

    try {
      await _adminChatService.sendAdminMessage(
        _selectedChatId!,
        _messageController.text.trim(),
      );
      _messageController.clear();
    } catch (e) {
      print('Error sending message: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  // Test method to create a sample message for debugging
  Future<void> _createTestMessage() async {
    if (_selectedChatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a chat first'),
          backgroundColor: Colors.orange[600],
        ),
      );
      return;
    }

    try {
      await _adminChatService.sendAdminMessage(
        _selectedChatId!,
        'Test message from admin - ${DateTime.now().toString().substring(11, 16)}',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test message sent!'),
          backgroundColor: Colors.green[600],
        ),
      );
    } catch (e) {
      print('Error sending test message: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Chat List Sidebar
        Container(
          width: 300,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border(right: BorderSide(color: Colors.grey[800]!)),
          ),
          child: Column(
            children: [
              // Chat List Header
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.chat_bubble_outline, color: Colors.blue[300]),
                    SizedBox(width: 8),
                    Text(
                      'Active Chats',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.refresh, color: Colors.grey[400], size: 20),
                      onPressed: _loadActiveChats,
                    ),
                    IconButton(
                      icon: Icon(Icons.bug_report, color: Colors.orange[400], size: 20),
                      onPressed: _createTestMessage,
                    ),
                  ],
                ),
              ),
              
              // Chat List
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: Colors.blue[300]))
                    : StreamBuilder<QuerySnapshot>(
                        stream: _adminChatService.getAdminSupportChats(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                'Error loading chats',
                                style: TextStyle(color: Colors.red[300]),
                              ),
                            );
                          }

                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
                          }

                          final chatRooms = snapshot.data?.docs ?? [];

                          if (chatRooms.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline,
                                    color: Colors.grey[600],
                                    size: 48,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No active chats',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: chatRooms.length,
                            itemBuilder: (context, index) {
                              final chatRoom = chatRooms[index].data() as Map<String, dynamic>;
                              final chatRoomId = chatRooms[index].id;
                              final isSelected = chatRoomId == _selectedChatId;
                              
                              return _buildChatListItem(chatRoom, chatRoomId, isSelected);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        
        // Chat Messages Area
        Expanded(
          child: _selectedChatId == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.grey[600],
                        size: 64,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Select a chat to start messaging',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                )
              : _buildChatMessagesArea(),
        ),
      ],
    );
  }

  Widget _buildChatListItem(Map<String, dynamic> chatRoom, String chatRoomId, bool isSelected) {
    final participants = List<String>.from(chatRoom['participants'] ?? []);
    final userId = participants.firstWhere(
      (id) => id != 'admin_support_001',
      orElse: () => 'Unknown',
    );
    final lastMessage = chatRoom['lastMessage'] ?? 'No messages yet';
    final lastMessageTime = chatRoom['lastMessageTime'];
    final unreadCount = 0; // We can implement this later

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue[300]!.withOpacity(0.1) : Colors.transparent,
        border: Border(
          bottom: BorderSide(color: Colors.grey[800]!, width: 0.5),
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[300],
          child: Text(
            userId.isNotEmpty ? userId.substring(0, 1).toUpperCase() : 'U',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: FutureBuilder<Map<String, dynamic>?>(
          future: _chatService.getUserInfo(userId),
          builder: (context, snapshot) {
            final userName = snapshot.data?['name'] ?? 'User ${userId.substring(0, 8)}...';
            return Text(
              userName,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            );
          },
        ),
        subtitle: Text(
          lastMessage.length > 30 ? '${lastMessage.substring(0, 30)}...' : lastMessage,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatTimestamp(lastMessageTime),
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 10,
              ),
            ),
            if (unreadCount > 0)
              Container(
                margin: EdgeInsets.only(top: 4),
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red[300],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        onTap: () async {
          final userInfo = await _chatService.getUserInfo(userId);
          setState(() {
            _selectedChatId = chatRoomId;
            _selectedChatUserName = userInfo?['name'] ?? 'User ${userId.substring(0, 8)}...';
          });
        },
      ),
    );
  }

  Widget _buildChatMessagesArea() {
    return Column(
      children: [
        // Chat Header
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.blue[300],
                child: Text(
                  'U',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedChatUserName ?? 'User Chat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Online',
                      style: TextStyle(
                        color: Colors.green[300],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.more_vert, color: Colors.grey[400]),
                onPressed: () {
                  // Show chat options
                },
              ),
            ],
          ),
        ),
        
        // Messages Area
        Expanded(
          child: Container(
            color: const Color(0xFF1A1A1A), // Ensure background color
            child: StreamBuilder<QuerySnapshot>(
              stream: _chatService.getMessagesStream(_selectedChatId!),
              builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading messages',
                    style: TextStyle(color: Colors.red[300]),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.blue[300]),
                );
              }

              final messages = snapshot.data?.docs ?? [];
              
              if (messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.grey[400],
                        size: 64,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No messages yet',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Start the conversation!',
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
                reverse: true,
                padding: EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final messageData = messages[index].data() as Map<String, dynamic>;
                  final senderId = messageData['senderId'] ?? '';
                  final isAdmin = senderId == 'admin_support_001';
                  
                  // Debug: Print message data
                  print('Admin Chat Widget - Message ${index}: $messageData');
                  print('Admin Chat Widget - Sender ID: $senderId, Is Admin: $isAdmin');
                  
                  return _buildMessageBubble(messageData, isAdmin);
                },
              );
              },
            ),
          ),
        ),
        
        // Message Input
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border(top: BorderSide(color: Colors.grey[800]!)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey[800]!),
                  ),
                  child: TextField(
                    controller: _messageController,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.blue[300],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.send, color: Colors.white),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> messageData, bool isAdmin) {
    final message = messageData['message'] ?? '';
    final timestamp = messageData['timestamp'];
    final senderEmail = messageData['senderEmail'] ?? 'Unknown';
    final senderName = isAdmin ? 'Admin Support' : senderEmail.split('@')[0];
    
    // Debug: Print bubble data
    print('Building message bubble: $message, isAdmin: $isAdmin, sender: $senderName');

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isAdmin ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isAdmin) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[600],
              child: Text(
                senderName.isNotEmpty ? senderName[0].toUpperCase() : 'U',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            SizedBox(width: 8),
          ],
          Flexible(
                          child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isAdmin ? Colors.blue[600] : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(20).copyWith(
                    bottomLeft: isAdmin ? Radius.circular(20) : Radius.circular(4),
                    bottomRight: isAdmin ? Radius.circular(4) : Radius.circular(20),
                  ),
                  border: isAdmin ? null : Border.all(color: Colors.grey[600]!, width: 1),
                ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isAdmin)
                    Text(
                      senderName,
                      style: TextStyle(
                        color: Colors.blue[300],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (!isAdmin) SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    _formatTimestamp(timestamp),
                    style: TextStyle(
                      color: isAdmin ? Colors.white70 : Colors.grey[300],
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isAdmin) ...[
            SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[300],
              child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Just now';
    
    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else {
      return 'Just now';
    }
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
} 