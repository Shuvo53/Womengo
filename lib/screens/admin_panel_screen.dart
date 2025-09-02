import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/admin_service.dart';
import '../services/admin_chat_service.dart';
// import '../widgets/admin_chat_widget.dart';
import '../widgets/admin_user_card.dart';
import '../widgets/admin_stats_card.dart';
import 'admin_support_chat_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  @override
  _AdminPanelScreenState createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminService _adminService = AdminService();
  
  // Statistics data
  Map<String, dynamic> _stats = {
    'totalUsers': 0,
    'activeUsers': 0,
    'pendingRequests': 0,
    'completedRequests': 0,
    'supportTickets': 0,
    'verifiedUsers': 0,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    try {
      final stats = await _adminService.getStatistics();
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    print('AdminPanelScreen build method called');
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          'Admin Panel',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadStatistics,
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/auth');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue[300],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey[400],
          tabs: [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.people), text: 'Users'),
            Tab(icon: Icon(Icons.chat), text: 'Support'),
            Tab(icon: Icon(Icons.settings), text: 'Settings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDashboardTab(),
          _buildUsersTab(),
          _buildSupportTab(),
          _buildSettingsTab(),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[300]!, Colors.purple[300]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Admin!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Monitor and manage your Womengo community',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 24),
          
          // Statistics Grid
          Text(
            'Platform Statistics',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
            children: [
              AdminStatsCard(
                title: 'Total Users',
                value: _stats['totalUsers'].toString(),
                icon: Icons.people,
                color: Colors.blue[300]!,
                subtitle: 'Registered users',
              ),
              AdminStatsCard(
                title: 'Active Users',
                value: _stats['activeUsers'].toString(),
                icon: Icons.online_prediction,
                color: Colors.green[300]!,
                subtitle: 'Currently online',
              ),
              AdminStatsCard(
                title: 'Pending Requests',
                value: _stats['pendingRequests'].toString(),
                icon: Icons.pending_actions,
                color: Colors.orange[300]!,
                subtitle: 'Awaiting response',
              ),
              AdminStatsCard(
                title: 'Support Tickets',
                value: _stats['supportTickets'].toString(),
                icon: Icons.support_agent,
                color: Colors.red[300]!,
                subtitle: 'Open tickets',
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Recent Activity
          Text(
            'Recent Activity',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[800]!, width: 1),
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('createdAt', descending: true)
                  .limit(5)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Error loading recent activity',
                      style: TextStyle(color: Colors.red[300]),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: Colors.blue[300]),
                  );
                }

                final users = snapshot.data?.docs ?? [];
                
                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final userData = users[index].data() as Map<String, dynamic>;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[300],
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        userData['name'] ?? 'Unknown User',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Joined ${_formatTimestamp(userData['createdAt'])}',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      trailing: Icon(
                        Icons.circle,
                        color: Colors.green[300],
                        size: 12,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          SizedBox(height: 24),
          
          // Quick Actions
          Text(
            'Quick Actions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.person_add,
                  title: 'Add User',
                  onTap: () => _showAddUserDialog(),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.broadcast_on_personal,
                  title: 'Send Notification',
                  onTap: () => _showNotificationDialog(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        // Search and Filter Bar
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[800]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[800]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.blue[300]!),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),
              PopupMenuButton<String>(
                icon: Icon(Icons.filter_list, color: Colors.white),
                onSelected: (value) {
                  // Handle filter selection
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'all', child: Text('All Users')),
                  PopupMenuItem(value: 'verified', child: Text('Verified')),
                  PopupMenuItem(value: 'unverified', child: Text('Unverified')),
                  PopupMenuItem(value: 'active', child: Text('Active')),
                  PopupMenuItem(value: 'inactive', child: Text('Inactive')),
                ],
              ),
            ],
          ),
        ),
        
        // Users List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading users',
                    style: TextStyle(color: Colors.red[300]),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.blue[300]),
                );
              }

              final users = snapshot.data?.docs ?? [];
              
              return ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final userData = users[index].data() as Map<String, dynamic>;
                  final userId = users[index].id;
                  
                                     return AdminUserCard(
                     userData: userData,
                     userId: userId,
                     onEdit: () => _showEditUserDialog(userId, userData),
                     onDelete: () => _showDeleteUserDialog(userId),
                     onVerify: () => _verifyUser(userId),
                     onFaceTime: () => _makeFaceTimeCall(userId, userData),
                     onMakeAdmin: () => _makeUserAdmin(userId),
                   );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSupportTab() {
    final AdminChatService adminChatService = AdminChatService();
    
    return Column(
      children: [
        // Support Header
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
          ),
          child: Row(
            children: [
              Icon(Icons.support_agent, color: Colors.blue[300], size: 24),
              SizedBox(width: 12),
              Text(
                'Live Support Chat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              StreamBuilder<int>(
                stream: adminChatService.getUnresolvedChatsCount(),
                builder: (context, snapshot) {
                  final unreadCount = snapshot.data ?? 0;
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: unreadCount > 0 ? Colors.red[300] : Colors.green[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      unreadCount > 0 ? '$unreadCount pending' : 'All resolved',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        
        // Support Chat Statistics and Quick Access
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Statistics Cards
                FutureBuilder<Map<String, int>>(
                  future: adminChatService.getChatStatistics(),
                  builder: (context, snapshot) {
                    final stats = snapshot.data ?? {'total': 0, 'active': 0, 'resolved': 0};
                    return Row(
                      children: [
                        Expanded(
                          child: _buildSupportStatCard(
                            'Total Chats',
                            stats['total']!,
                            Icons.chat_bubble_outline,
                            Colors.blue[300]!,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildSupportStatCard(
                            'Active',
                            stats['active']!,
                            Icons.chat,
                            Colors.orange[300]!,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildSupportStatCard(
                            'Resolved',
                            stats['resolved']!,
                            Icons.check_circle,
                            Colors.green[300]!,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                
                SizedBox(height: 24),
                
                // Quick Access Button
                Container(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminSupportChatScreen(),
                        ),
                      );
                    },
                    icon: Icon(Icons.chat, color: Colors.white),
                    label: Text(
                      'View All Support Chats',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 16),
                
                // Recent Chats Preview
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[800]!),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.history, color: Colors.grey[400], size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Recent Support Chats',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: adminChatService.getAdminSupportChats(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return Center(
                                  child: CircularProgressIndicator(color: Colors.blue[300]),
                                );
                              }
                              
                              final chats = snapshot.data?.docs ?? [];
                              
                              if (chats.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.chat_bubble_outline,
                                        color: Colors.grey[400],
                                        size: 48,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'No support chats yet',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              
                              return ListView.builder(
                                itemCount: chats.length > 3 ? 3 : chats.length,
                                itemBuilder: (context, index) {
                                  final chat = chats[index].data() as Map<String, dynamic>;
                                  final participants = List<String>.from(chat['participants']);
                                  final userId = participants.firstWhere(
                                    (id) => id != 'admin_support_001',
                                    orElse: () => 'Unknown',
                                  );
                                  
                                  return ListTile(
                                    leading: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: Colors.blue[300],
                                      child: Icon(Icons.person, color: Colors.white, size: 16),
                                    ),
                                    title: Text(
                                      'User ${userId.substring(0, 8)}...',
                                      style: TextStyle(color: Colors.white, fontSize: 14),
                                    ),
                                    subtitle: Text(
                                      chat['lastMessage'] ?? 'No messages',
                                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    dense: true,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupportStatCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value.toString(),
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Admin Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24),
          
          // System Settings
          _buildSettingsSection(
            'System Settings',
            [
              _buildSettingsTile(
                icon: Icons.notifications,
                title: 'Notification Settings',
                subtitle: 'Configure system notifications',
                onTap: () => _showNotificationSettings(),
              ),
              _buildSettingsTile(
                icon: Icons.security,
                title: 'Security Settings',
                subtitle: 'Manage security policies',
                onTap: () => _showSecuritySettings(),
              ),
              _buildSettingsTile(
                icon: Icons.backup,
                title: 'Backup & Restore',
                subtitle: 'Manage data backups',
                onTap: () => _showBackupSettings(),
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // User Management Settings
          _buildSettingsSection(
            'User Management',
            [
              _buildSettingsTile(
                icon: Icons.verified_user,
                title: 'Verification Settings',
                subtitle: 'Configure user verification',
                onTap: () => _showVerificationSettings(),
              ),
              _buildSettingsTile(
                icon: Icons.block,
                title: 'Blocking Policies',
                subtitle: 'Manage user blocking rules',
                onTap: () => _showBlockingSettings(),
              ),
              _buildSettingsTile(
                icon: Icons.privacy_tip,
                title: 'Privacy Settings',
                subtitle: 'Configure privacy policies',
                onTap: () => _showPrivacySettings(),
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Support Settings
          _buildSettingsSection(
            'Support Settings',
            [
              _buildSettingsTile(
                icon: Icons.auto_awesome,
                title: 'Auto-Response',
                subtitle: 'Configure automated responses',
                onTap: () => _showAutoResponseSettings(),
              ),
              _buildSettingsTile(
                icon: Icons.schedule,
                title: 'Support Hours',
                subtitle: 'Set support availability',
                onTap: () => _showSupportHoursSettings(),
              ),
              _buildSettingsTile(
                icon: Icons.assignment,
                title: 'Ticket Categories',
                subtitle: 'Manage support categories',
                onTap: () => _showTicketCategoriesSettings(),
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Danger Zone
          _buildSettingsSection(
            'Danger Zone',
            [
              _buildSettingsTile(
                icon: Icons.delete_forever,
                title: 'Delete All Data',
                subtitle: 'Permanently delete all data',
                onTap: () => _showDeleteAllDataDialog(),
                isDestructive: true,
              ),
              _buildSettingsTile(
                icon: Icons.logout,
                title: 'Reset Admin Panel',
                subtitle: 'Reset all admin settings',
                onTap: () => _showResetAdminDialog(),
                isDestructive: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[800]!, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue[300], size: 32),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDestructive ? Colors.red[800]! : Colors.grey[800]!,
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDestructive 
                ? Colors.red[300]!.withOpacity(0.1)
                : Colors.blue[300]!.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red[300] : Colors.blue[300],
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.red[300] : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.grey[600],
          size: 16,
        ),
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Recently';
    
    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else {
      return 'Recently';
    }
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  // Dialog methods
  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Add New User',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This feature will be implemented soon.',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Send Notification',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This feature will be implemented soon.',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(String userId, Map<String, dynamic> userData) {
    showDialog(
      context: context,
      builder: (context) => _EditUserDialog(
        userId: userId,
        userData: userData,
        adminService: _adminService,
      ),
    );
  }

  void _showDeleteUserDialog(String userId) async {
    try {
      // Get user data first
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      
      if (!userDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User not found'),
            backgroundColor: Colors.red[600],
          ),
        );
        return;
      }
      
      final userData = userDoc.data() as Map<String, dynamic>;
      final userName = userData['name'] ?? 'Unknown User';
      final userEmail = userData['email'] ?? 'No email';
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          title: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.red[300]),
              SizedBox(width: 8),
              Text(
                'Delete User',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to permanently delete this user?',
                style: TextStyle(color: Colors.grey[300]),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[800]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Details:',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('Name: $userName', style: TextStyle(color: Colors.grey[300])),
                    Text('Email: $userEmail', style: TextStyle(color: Colors.grey[300])),
                    Text('ID: $userId', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[900]!.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[300], size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This action cannot be undone!',
                        style: TextStyle(
                          color: Colors.red[300],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                try {
                  await _adminService.deleteUser(userId);
                  await _adminService.addSystemLog(
                    'Admin deleted user: $userName (ID: $userId)',
                    'warning'
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('User "$userName" deleted successfully'),
                      backgroundColor: Colors.green[600],
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete user: $e'),
                      backgroundColor: Colors.red[600],
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_forever, color: Colors.white, size: 18),
                  SizedBox(width: 4),
                  Text('Delete', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading user data: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _verifyUser(String userId) async {
    try {
      // Get current user data to check verification status
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      
      if (!userDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User not found'),
            backgroundColor: Colors.red[600],
          ),
        );
        return;
      }
      
      final userData = userDoc.data() as Map<String, dynamic>;
      final isCurrentlyVerified = userData['isVerified'] ?? false;
      final userName = userData['name'] ?? 'Unknown User';
      
      // Toggle verification status
      if (isCurrentlyVerified) {
        await _adminService.updateUser(userId, {
          'isVerified': false,
          'verifiedAt': null,
        });
        await _adminService.addSystemLog(
          'Admin unverified user: $userName (ID: $userId)',
          'info'
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User unverified successfully'),
            backgroundColor: Colors.orange[600],
          ),
        );
      } else {
        await _adminService.verifyUser(userId);
        await _adminService.addSystemLog(
          'Admin verified user: $userName (ID: $userId)',
          'info'
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User verified successfully'),
            backgroundColor: Colors.green[600],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update user verification: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _makeFaceTimeCall(String userId, Map<String, dynamic> userData) async {
    try {
      // Get admin's phone number
      final adminPhoneNumber = await _adminService.getAdminPhoneNumber();
      
      if (adminPhoneNumber == null || adminPhoneNumber.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Admin phone number not configured'),
            backgroundColor: Colors.red[600],
          ),
        );
        return;
      }

      final userName = userData['name'] ?? 'Unknown User';
      
      // Show FaceTime confirmation dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: const Color(0xFF2A2A2A),
            title: Row(
              children: [
                Icon(Icons.videocam, color: Colors.blue[300]),
                SizedBox(width: 8),
                Text(
                  'FaceTime Call',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Initiate FaceTime call with:',
                  style: TextStyle(color: Colors.grey[400]),
                ),
                SizedBox(height: 8),
                Text(
                  userName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[800]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.phone, color: Colors.blue[300], size: 20),
                      SizedBox(width: 8),
                      Text(
                        'From: $adminPhoneNumber',
                        style: TextStyle(color: Colors.blue[300]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await _initiateFaceTimeCall(adminPhoneNumber, userName);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam, color: Colors.white, size: 18),
                    SizedBox(width: 4),
                    Text('Start FaceTime', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to initiate FaceTime call: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _makeUserAdmin(String userId) async {
    try {
      await _adminService.updateUser(userId, {
        'isAdmin': true,
        'role': 'admin',
        'userType': 'Admin',
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User promoted to admin successfully'),
          backgroundColor: Colors.green[600],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to promote user to admin'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  // Admin phone number method moved to AdminService

  Future<void> _initiateFaceTimeCall(String phoneNumber, String userName) async {
    try {
      bool callInitiated = false;
      
      // Try FaceTime URL scheme for iOS first
      final Uri facetimeUri = Uri(scheme: 'facetime', path: phoneNumber);
      
      if (await canLaunchUrl(facetimeUri)) {
        await launchUrl(facetimeUri);
        callInitiated = true;
      } else {
        // Fallback to regular phone call if FaceTime is not available
        final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
        
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
          callInitiated = true;
        }
      }
      
      if (callInitiated) {
        // Show success dialog for any successful call
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2A2A2A),
              title: Row(
                children: [
                  Icon(Icons.phone, color: Colors.green[300]),
                  SizedBox(width: 8),
                  Text(
                    'Call Initiated',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Text(
                'Calling $userName...',
                style: TextStyle(color: Colors.grey[300]),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.blue[300]),
                  ),
                ),
              ],
            );
          },
        );

        // Log the admin action
        await _adminService.addSystemLog(
          'Admin initiated call with user: $userName',
          'info'
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch calling app'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error initiating call: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  // Settings dialog methods
  void _showNotificationSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _NotificationSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _SecuritySettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showBackupSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _BackupSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showVerificationSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _VerificationSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showBlockingSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _BlockingSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showPrivacySettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _PrivacySettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showAutoResponseSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _AutoResponseSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showSupportHoursSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _SupportHoursSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showTicketCategoriesSettings() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _TicketCategoriesSettingsDialog(adminService: _adminService);
      },
    );
  }

  void _showDeleteAllDataDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _DeleteAllDataDialog(adminService: _adminService);
      },
    );
  }

  void _showResetAdminDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _ResetAdminDialog(adminService: _adminService);
      },
    );
  }
}

// Notification Settings Dialog
class _NotificationSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _NotificationSettingsDialog({required this.adminService});

  @override
  _NotificationSettingsDialogState createState() => _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState extends State<_NotificationSettingsDialog> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _systemAlerts = true;
  bool _userRegistrationNotifs = true;
  bool _emergencyAlerts = true;
  bool _supportTicketNotifs = true;
  
  final TextEditingController _phoneController = TextEditingController();
  String? _currentPhoneNumber;

  @override
  void initState() {
    super.initState();
    _loadCurrentPhoneNumber();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentPhoneNumber() async {
    final phoneNumber = await widget.adminService.getAdminPhoneNumber();
    setState(() {
      _currentPhoneNumber = phoneNumber;
      _phoneController.text = phoneNumber ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Notification Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSwitchTile(
              'Push Notifications',
              'Enable push notifications for admin alerts',
              _pushNotifications,
              (value) => setState(() => _pushNotifications = value),
            ),
            _buildSwitchTile(
              'Email Notifications',
              'Receive notifications via email',
              _emailNotifications,
              (value) => setState(() => _emailNotifications = value),
            ),
            _buildSwitchTile(
              'System Alerts',
              'Critical system alerts and warnings',
              _systemAlerts,
              (value) => setState(() => _systemAlerts = value),
            ),
            _buildSwitchTile(
              'User Registration',
              'Notify when new users register',
              _userRegistrationNotifs,
              (value) => setState(() => _userRegistrationNotifs = value),
            ),
            _buildSwitchTile(
              'Emergency Alerts',
              'Immediate alerts for emergency requests',
              _emergencyAlerts,
              (value) => setState(() => _emergencyAlerts = value),
            ),
            _buildSwitchTile(
              'Support Tickets',
              'Notify for new support tickets',
              _supportTicketNotifs,
              (value) => setState(() => _supportTicketNotifs = value),
            ),
            SizedBox(height: 16),
            Divider(color: Colors.grey[600]),
            SizedBox(height: 16),
            Text(
              'FaceTime Configuration',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[600]!),
              ),
              child: TextField(
                controller: _phoneController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Admin Phone Number',
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  hintText: 'Enter phone number for FaceTime calls',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixIcon: Icon(Icons.phone, color: Colors.blue[300]),
                ),
                keyboardType: TextInputType.phone,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This number will be used to initiate FaceTime calls with users',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveNotificationSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveNotificationSettings() async {
    final settings = {
      'pushNotifications': _pushNotifications,
      'emailNotifications': _emailNotifications,
      'systemAlerts': _systemAlerts,
      'userRegistrationNotifs': _userRegistrationNotifs,
      'emergencyAlerts': _emergencyAlerts,
      'supportTicketNotifs': _supportTicketNotifs,
    };
    
    // Save notification settings
    await widget.adminService.saveAdminSettings('notifications', settings);
    
    // Update phone number if changed
    final newPhoneNumber = _phoneController.text.trim();
    if (newPhoneNumber != _currentPhoneNumber && newPhoneNumber.isNotEmpty) {
      await widget.adminService.updateAdminPhoneNumber(newPhoneNumber);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Security Settings Dialog
class _SecuritySettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _SecuritySettingsDialog({required this.adminService});

  @override
  _SecuritySettingsDialogState createState() => _SecuritySettingsDialogState();
}

class _SecuritySettingsDialogState extends State<_SecuritySettingsDialog> {
  int _sessionTimeout = 30;
  int _maxLoginAttempts = 5;
  bool _requireTwoFactor = false;
  bool _requireStrongPasswords = true;
  int _passwordMinLength = 8;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Security Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSliderSetting(
              'Session Timeout (minutes)',
              _sessionTimeout.toDouble(),
              5.0,
              120.0,
              (value) => setState(() => _sessionTimeout = value.round()),
            ),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Max Login Attempts',
              _maxLoginAttempts.toDouble(),
              3.0,
              10.0,
              (value) => setState(() => _maxLoginAttempts = value.round()),
            ),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Password Min Length',
              _passwordMinLength.toDouble(),
              6.0,
              20.0,
              (value) => setState(() => _passwordMinLength = value.round()),
            ),
            SizedBox(height: 16),
            _buildSwitchTile(
              'Two-Factor Authentication',
              'Require 2FA for admin accounts',
              _requireTwoFactor,
              (value) => setState(() => _requireTwoFactor = value),
            ),
            _buildSwitchTile(
              'Strong Password Policy',
              'Require complex passwords',
              _requireStrongPasswords,
              (value) => setState(() => _requireStrongPasswords = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveSecuritySettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveSecuritySettings() async {
    final settings = {
      'sessionTimeout': _sessionTimeout,
      'maxLoginAttempts': _maxLoginAttempts,
      'requireTwoFactor': _requireTwoFactor,
      'requireStrongPasswords': _requireStrongPasswords,
      'passwordMinLength': _passwordMinLength,
    };
    
    await widget.adminService.saveAdminSettings('security', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Security settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Backup Settings Dialog
class _BackupSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _BackupSettingsDialog({required this.adminService});

  @override
  _BackupSettingsDialogState createState() => _BackupSettingsDialogState();
}

class _BackupSettingsDialogState extends State<_BackupSettingsDialog> {
  bool _autoBackupEnabled = true;
  String _backupFrequency = 'daily';
  int _retentionDays = 30;
  bool _includeUserData = true;
  bool _includeSystemLogs = true;
  bool _includeMedia = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Backup & Restore Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSwitchTile(
              'Automatic Backups',
              'Enable scheduled automatic backups',
              _autoBackupEnabled,
              (value) => setState(() => _autoBackupEnabled = value),
            ),
            SizedBox(height: 16),
            Text(
              'Backup Frequency',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            _buildDropdown(),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Retention Period (days)',
              _retentionDays.toDouble(),
              7.0,
              365.0,
              (value) => setState(() => _retentionDays = value.round()),
            ),
            SizedBox(height: 16),
            Text(
              'Include in Backup',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            _buildSwitchTile(
              'User Data',
              'Include user profiles and data',
              _includeUserData,
              (value) => setState(() => _includeUserData = value),
            ),
            _buildSwitchTile(
              'System Logs',
              'Include system and activity logs',
              _includeSystemLogs,
              (value) => setState(() => _includeSystemLogs = value),
            ),
            _buildSwitchTile(
              'Media Files',
              'Include uploaded images and files',
              _includeMedia,
              (value) => setState(() => _includeMedia = value),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _createBackupNow,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
                    child: Text('Backup Now', style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _showRestoreDialog,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[600]),
                    child: Text('Restore', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveBackupSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[600]!),
      ),
      child: DropdownButton<String>(
        value: _backupFrequency,
        isExpanded: true,
        dropdownColor: const Color(0xFF1A1A1A),
        style: TextStyle(color: Colors.white),
        underline: SizedBox(),
        items: [
          DropdownMenuItem(value: 'hourly', child: Text('Hourly')),
          DropdownMenuItem(value: 'daily', child: Text('Daily')),
          DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
          DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
        ],
        onChanged: (value) => setState(() => _backupFrequency = value!),
      ),
    );
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min ~/ 5).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _createBackupNow() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.blue[300]),
            SizedBox(width: 16),
            Text('Creating backup...', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    await widget.adminService.createBackup({
      'includeUserData': _includeUserData,
      'includeSystemLogs': _includeSystemLogs,
      'includeMedia': _includeMedia,
    });

    Navigator.of(context).pop(); // Close loading dialog
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Backup created successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _showRestoreDialog() {
    // Implementation for restore dialog would go here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Restore functionality coming soon'),
        backgroundColor: Colors.orange[600],
      ),
    );
  }

  Future<void> _saveBackupSettings() async {
    final settings = {
      'autoBackupEnabled': _autoBackupEnabled,
      'backupFrequency': _backupFrequency,
      'retentionDays': _retentionDays,
      'includeUserData': _includeUserData,
      'includeSystemLogs': _includeSystemLogs,
      'includeMedia': _includeMedia,
    };
    
    await widget.adminService.saveAdminSettings('backup', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Backup settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Verification Settings Dialog
class _VerificationSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _VerificationSettingsDialog({required this.adminService});

  @override
  _VerificationSettingsDialogState createState() => _VerificationSettingsDialogState();
}

class _VerificationSettingsDialogState extends State<_VerificationSettingsDialog> {
  bool _requireEmailVerification = true;
  bool _requirePhoneVerification = true;
  bool _requireDocumentVerification = false;
  bool _autoVerifyEmail = false;
  int _verificationTimeout = 24;
  String _verificationMethod = 'manual';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Verification Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSwitchTile(
              'Email Verification',
              'Require email verification for new users',
              _requireEmailVerification,
              (value) => setState(() => _requireEmailVerification = value),
            ),
            _buildSwitchTile(
              'Phone Verification',
              'Require phone number verification',
              _requirePhoneVerification,
              (value) => setState(() => _requirePhoneVerification = value),
            ),
            _buildSwitchTile(
              'Document Verification',
              'Require identity document verification',
              _requireDocumentVerification,
              (value) => setState(() => _requireDocumentVerification = value),
            ),
            _buildSwitchTile(
              'Auto-verify Email',
              'Automatically verify email addresses',
              _autoVerifyEmail,
              (value) => setState(() => _autoVerifyEmail = value),
            ),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Verification Timeout (hours)',
              _verificationTimeout.toDouble(),
              1.0,
              168.0,
              (value) => setState(() => _verificationTimeout = value.round()),
            ),
            SizedBox(height: 16),
            Text(
              'Verification Method',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[600]!),
              ),
              child: DropdownButton<String>(
                value: _verificationMethod,
                isExpanded: true,
                dropdownColor: const Color(0xFF1A1A1A),
                style: TextStyle(color: Colors.white),
                underline: SizedBox(),
                items: [
                  DropdownMenuItem(value: 'manual', child: Text('Manual Review')),
                  DropdownMenuItem(value: 'automatic', child: Text('Automatic')),
                  DropdownMenuItem(value: 'hybrid', child: Text('Hybrid (Auto + Manual)')),
                ],
                onChanged: (value) => setState(() => _verificationMethod = value!),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveVerificationSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min ~/ 5).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveVerificationSettings() async {
    final settings = {
      'requireEmailVerification': _requireEmailVerification,
      'requirePhoneVerification': _requirePhoneVerification,
      'requireDocumentVerification': _requireDocumentVerification,
      'autoVerifyEmail': _autoVerifyEmail,
      'verificationTimeout': _verificationTimeout,
      'verificationMethod': _verificationMethod,
    };
    
    await widget.adminService.saveAdminSettings('verification', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Verification settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Blocking Settings Dialog
class _BlockingSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _BlockingSettingsDialog({required this.adminService});

  @override
  _BlockingSettingsDialogState createState() => _BlockingSettingsDialogState();
}

class _BlockingSettingsDialogState extends State<_BlockingSettingsDialog> {
  bool _autoBlockEnabled = true;
  int _violationThreshold = 3;
  int _tempBlockDuration = 24;
  bool _allowAppeals = true;
  bool _blockSpamUsers = true;
  bool _blockInactiveUsers = false;
  int _inactivityPeriod = 90;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Blocking Policies',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSwitchTile(
              'Auto-Block System',
              'Automatically block users based on violations',
              _autoBlockEnabled,
              (value) => setState(() => _autoBlockEnabled = value),
            ),
            _buildSliderSetting(
              'Violation Threshold',
              _violationThreshold.toDouble(),
              1.0,
              10.0,
              (value) => setState(() => _violationThreshold = value.round()),
            ),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Temp Block Duration (hours)',
              _tempBlockDuration.toDouble(),
              1.0,
              168.0,
              (value) => setState(() => _tempBlockDuration = value.round()),
            ),
            SizedBox(height: 16),
            _buildSwitchTile(
              'Allow Appeals',
              'Let users appeal blocking decisions',
              _allowAppeals,
              (value) => setState(() => _allowAppeals = value),
            ),
            _buildSwitchTile(
              'Block Spam Users',
              'Automatically detect and block spam accounts',
              _blockSpamUsers,
              (value) => setState(() => _blockSpamUsers = value),
            ),
            _buildSwitchTile(
              'Block Inactive Users',
              'Block users after extended inactivity',
              _blockInactiveUsers,
              (value) => setState(() => _blockInactiveUsers = value),
            ),
            if (_blockInactiveUsers) ...[
              SizedBox(height: 16),
              _buildSliderSetting(
                'Inactivity Period (days)',
                _inactivityPeriod.toDouble(),
                30.0,
                365.0,
                (value) => setState(() => _inactivityPeriod = value.round()),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveBlockingSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min ~/ 5).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveBlockingSettings() async {
    final settings = {
      'autoBlockEnabled': _autoBlockEnabled,
      'violationThreshold': _violationThreshold,
      'tempBlockDuration': _tempBlockDuration,
      'allowAppeals': _allowAppeals,
      'blockSpamUsers': _blockSpamUsers,
      'blockInactiveUsers': _blockInactiveUsers,
      'inactivityPeriod': _inactivityPeriod,
    };
    
    await widget.adminService.saveAdminSettings('blocking', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Blocking settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Privacy Settings Dialog
class _PrivacySettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _PrivacySettingsDialog({required this.adminService});

  @override
  _PrivacySettingsDialogState createState() => _PrivacySettingsDialogState();
}

class _PrivacySettingsDialogState extends State<_PrivacySettingsDialog> {
  int _dataRetentionDays = 365;
  bool _allowDataExport = true;
  bool _requireConsentForData = true;
  bool _anonymizeData = false;
  String _privacyLevel = 'standard';
  bool _shareAnalytics = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Privacy Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSliderSetting(
              'Data Retention (days)',
              _dataRetentionDays.toDouble(),
              30.0,
              1095.0,
              (value) => setState(() => _dataRetentionDays = value.round()),
            ),
            SizedBox(height: 16),
            _buildSwitchTile(
              'Allow Data Export',
              'Let users export their personal data',
              _allowDataExport,
              (value) => setState(() => _allowDataExport = value),
            ),
            _buildSwitchTile(
              'Require Data Consent',
              'Require explicit consent for data collection',
              _requireConsentForData,
              (value) => setState(() => _requireConsentForData = value),
            ),
            _buildSwitchTile(
              'Anonymize User Data',
              'Remove personal identifiers from data',
              _anonymizeData,
              (value) => setState(() => _anonymizeData = value),
            ),
            _buildSwitchTile(
              'Share Analytics',
              'Share anonymous usage analytics',
              _shareAnalytics,
              (value) => setState(() => _shareAnalytics = value),
            ),
            SizedBox(height: 16),
            Text(
              'Privacy Level',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[600]!),
              ),
              child: DropdownButton<String>(
                value: _privacyLevel,
                isExpanded: true,
                dropdownColor: const Color(0xFF1A1A1A),
                style: TextStyle(color: Colors.white),
                underline: SizedBox(),
                items: [
                  DropdownMenuItem(value: 'minimal', child: Text('Minimal Collection')),
                  DropdownMenuItem(value: 'standard', child: Text('Standard')),
                  DropdownMenuItem(value: 'enhanced', child: Text('Enhanced Privacy')),
                ],
                onChanged: (value) => setState(() => _privacyLevel = value!),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _savePrivacySettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min ~/ 30).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _savePrivacySettings() async {
    final settings = {
      'dataRetentionDays': _dataRetentionDays,
      'allowDataExport': _allowDataExport,
      'requireConsentForData': _requireConsentForData,
      'anonymizeData': _anonymizeData,
      'privacyLevel': _privacyLevel,
      'shareAnalytics': _shareAnalytics,
    };
    
    await widget.adminService.saveAdminSettings('privacy', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Privacy settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Auto-Response Settings Dialog
class _AutoResponseSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _AutoResponseSettingsDialog({required this.adminService});

  @override
  _AutoResponseSettingsDialogState createState() => _AutoResponseSettingsDialogState();
}

class _AutoResponseSettingsDialogState extends State<_AutoResponseSettingsDialog> {
  bool _autoResponseEnabled = true;
  int _responseDelaySeconds = 30;
  List<Map<String, String>> _responses = [
    {'trigger': 'hello', 'response': 'Hello! How can I help you today?'},
    {'trigger': 'help', 'response': 'I\'m here to help! Please describe your issue.'},
    {'trigger': 'emergency', 'response': 'This is an emergency response. Help is on the way!'},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Auto-Response Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSwitchTile(
              'Enable Auto-Response',
              'Automatically respond to common queries',
              _autoResponseEnabled,
              (value) => setState(() => _autoResponseEnabled = value),
            ),
            SizedBox(height: 16),
            _buildSliderSetting(
              'Response Delay (seconds)',
              _responseDelaySeconds.toDouble(),
              0.0,
              300.0,
              (value) => setState(() => _responseDelaySeconds = value.round()),
            ),
            SizedBox(height: 16),
            Text(
              'Response Templates',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            ..._responses.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, String> response = entry.value;
              return _buildResponseCard(index, response);
            }).toList(),
            SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: _addNewResponse,
                icon: Icon(Icons.add, color: Colors.white),
                label: Text('Add Response', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveAutoResponseSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildResponseCard(int index, Map<String, String> response) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Trigger: ${response['trigger']}',
                  style: TextStyle(color: Colors.blue[300], fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: () => _removeResponse(index),
                icon: Icon(Icons.delete, color: Colors.red[300], size: 20),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            'Response: ${response['response']}',
            style: TextStyle(color: Colors.grey[300], fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _addNewResponse() {
    setState(() {
      _responses.add({'trigger': 'new_trigger', 'response': 'New response'});
    });
  }

  void _removeResponse(int index) {
    setState(() {
      _responses.removeAt(index);
    });
  }

  Widget _buildSliderSetting(String title, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ${value.round()}',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min ~/ 10).round(),
          activeColor: Colors.blue[300],
          inactiveColor: Colors.grey[600],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveAutoResponseSettings() async {
    final settings = {
      'autoResponseEnabled': _autoResponseEnabled,
      'responseDelaySeconds': _responseDelaySeconds,
      'responses': _responses,
    };
    
    await widget.adminService.saveAdminSettings('autoResponse', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Auto-response settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Support Hours Settings Dialog
class _SupportHoursSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _SupportHoursSettingsDialog({required this.adminService});

  @override
  _SupportHoursSettingsDialogState createState() => _SupportHoursSettingsDialogState();
}

class _SupportHoursSettingsDialogState extends State<_SupportHoursSettingsDialog> {
  bool _supportEnabled = true;
  TimeOfDay _startTime = TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = TimeOfDay(hour: 17, minute: 0);
  Set<String> _workingDays = {'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'};
  String _timezone = 'UTC';
  bool _holidaySupport = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Support Hours Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSwitchTile(
              'Support Available',
              'Enable customer support service',
              _supportEnabled,
              (value) => setState(() => _supportEnabled = value),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTimePicker(
                    'Start Time',
                    _startTime,
                    (time) => setState(() => _startTime = time),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTimePicker(
                    'End Time',
                    _endTime,
                    (time) => setState(() => _endTime = time),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Working Days',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            ..._buildDayCheckboxes(),
            SizedBox(height: 16),
            Text(
              'Timezone',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[600]!),
              ),
              child: DropdownButton<String>(
                value: _timezone,
                isExpanded: true,
                dropdownColor: const Color(0xFF1A1A1A),
                style: TextStyle(color: Colors.white),
                underline: SizedBox(),
                items: [
                  DropdownMenuItem(value: 'UTC', child: Text('UTC')),
                  DropdownMenuItem(value: 'EST', child: Text('Eastern Time')),
                  DropdownMenuItem(value: 'PST', child: Text('Pacific Time')),
                  DropdownMenuItem(value: 'GMT', child: Text('Greenwich Mean Time')),
                ],
                onChanged: (value) => setState(() => _timezone = value!),
              ),
            ),
            SizedBox(height: 16),
            _buildSwitchTile(
              'Holiday Support',
              'Provide support during holidays',
              _holidaySupport,
              (value) => setState(() => _holidaySupport = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveSupportHoursSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildTimePicker(String label, TimeOfDay time, Function(TimeOfDay) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: time,
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.dark(
                      primary: Colors.blue[300]!,
                      onPrimary: Colors.white,
                      surface: const Color(0xFF2A2A2A),
                      onSurface: Colors.white,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              onChanged(picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[600]!),
            ),
            child: Text(
              time.format(context),
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDayCheckboxes() {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days.map((day) {
      return CheckboxListTile(
        title: Text(day, style: TextStyle(color: Colors.white)),
        value: _workingDays.contains(day),
        onChanged: (bool? value) {
          setState(() {
            if (value == true) {
              _workingDays.add(day);
            } else {
              _workingDays.remove(day);
            }
          });
        },
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.zero,
      );
    }).toList();
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[300],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveSupportHoursSettings() async {
    final settings = {
      'supportEnabled': _supportEnabled,
      'startTime': '${_startTime.hour}:${_startTime.minute.toString().padLeft(2, '0')}',
      'endTime': '${_endTime.hour}:${_endTime.minute.toString().padLeft(2, '0')}',
      'workingDays': _workingDays.toList(),
      'timezone': _timezone,
      'holidaySupport': _holidaySupport,
    };
    
    await widget.adminService.saveAdminSettings('supportHours', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Support hours settings saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Ticket Categories Settings Dialog
class _TicketCategoriesSettingsDialog extends StatefulWidget {
  final AdminService adminService;

  const _TicketCategoriesSettingsDialog({required this.adminService});

  @override
  _TicketCategoriesSettingsDialogState createState() => _TicketCategoriesSettingsDialogState();
}

class _TicketCategoriesSettingsDialogState extends State<_TicketCategoriesSettingsDialog> {
  List<Map<String, dynamic>> _categories = [
    {'name': 'Technical Issues', 'priority': 'high', 'color': 'red'},
    {'name': 'Account Problems', 'priority': 'medium', 'color': 'orange'},
    {'name': 'Feature Requests', 'priority': 'low', 'color': 'blue'},
    {'name': 'General Inquiry', 'priority': 'low', 'color': 'green'},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        'Ticket Categories',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage Support Categories',
              style: TextStyle(color: Colors.grey[300], fontSize: 14),
            ),
            SizedBox(height: 16),
            ..._categories.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> category = entry.value;
              return _buildCategoryCard(index, category);
            }).toList(),
            SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: _addNewCategory,
                icon: Icon(Icons.add, color: Colors.white),
                label: Text('Add Category', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _saveTicketCategoriesSettings();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[300]),
          child: Text('Save Settings', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(int index, Map<String, dynamic> category) {
    Color categoryColor = _getColorFromString(category['color']);
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: categoryColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: categoryColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category['name'],
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Priority: ${category['priority']}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeCategory(index),
            icon: Icon(Icons.delete, color: Colors.red[300], size: 20),
          ),
        ],
      ),
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'red':
        return Colors.red[300]!;
      case 'orange':
        return Colors.orange[300]!;
      case 'blue':
        return Colors.blue[300]!;
      case 'green':
        return Colors.green[300]!;
      default:
        return Colors.grey[300]!;
    }
  }

  void _addNewCategory() {
    setState(() {
      _categories.add({
        'name': 'New Category',
        'priority': 'medium',
        'color': 'blue',
      });
    });
  }

  void _removeCategory(int index) {
    setState(() {
      _categories.removeAt(index);
    });
  }

  Future<void> _saveTicketCategoriesSettings() async {
    final settings = {
      'categories': _categories,
    };
    
    await widget.adminService.saveAdminSettings('ticketCategories', settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket categories saved successfully'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Delete All Data Dialog
class _DeleteAllDataDialog extends StatelessWidget {
  final AdminService adminService;

  const _DeleteAllDataDialog({required this.adminService});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.red[300]),
          SizedBox(width: 8),
          Text(
            'Delete All Data',
            style: TextStyle(color: Colors.red[300], fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This action will permanently delete ALL data from the system:',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 16),
          _buildWarningItem('• All user accounts and profiles'),
          _buildWarningItem('• All chat messages and conversations'),
          _buildWarningItem('• All safety requests and history'),
          _buildWarningItem('• All system logs and analytics'),
          _buildWarningItem('• All admin settings and configurations'),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[900]!.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[600]!),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red[300]),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This action cannot be undone!',
                    style: TextStyle(color: Colors.red[300], fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () => _confirmDelete(context),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
          child: Text('DELETE ALL DATA', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildWarningItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey[300]),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Final Confirmation',
          style: TextStyle(color: Colors.red[300], fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Type "DELETE ALL DATA" to confirm this irreversible action:',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close confirmation
              Navigator.of(context).pop(); // Close main dialog
              _executeDelete(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('CONFIRM DELETE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _executeDelete(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.red[300]),
            SizedBox(width: 16),
            Text('Deleting all data...', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    try {
      await adminService.deleteAllData();
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('All data has been deleted successfully'),
          backgroundColor: Colors.red[600],
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting data: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }
}

// Reset Admin Dialog
class _ResetAdminDialog extends StatelessWidget {
  final AdminService adminService;

  const _ResetAdminDialog({required this.adminService});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Row(
        children: [
          Icon(Icons.refresh, color: Colors.orange[300]),
          SizedBox(width: 8),
          Text(
            'Reset Admin Panel',
            style: TextStyle(color: Colors.orange[300], fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This will reset all admin panel settings to default values:',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 16),
          _buildResetItem('• All notification preferences'),
          _buildResetItem('• Security and privacy settings'),
          _buildResetItem('• Support hours and categories'),
          _buildResetItem('• Auto-response templates'),
          _buildResetItem('• Backup configurations'),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[900]!.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange[600]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange[300]),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'User data will not be affected',
                    style: TextStyle(color: Colors.orange[300], fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () async {
            await _executeReset(context);
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[600]),
          child: Text('RESET SETTINGS', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildResetItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey[300]),
      ),
    );
  }

  Future<void> _executeReset(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.orange[300]),
            SizedBox(width: 16),
            Text('Resetting admin settings...', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    try {
      await adminService.resetAdminSettings();
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Admin settings have been reset to defaults'),
          backgroundColor: Colors.orange[600],
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error resetting settings: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }
}

// Edit User Dialog
class _EditUserDialog extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;
  final AdminService adminService;

  const _EditUserDialog({
    required this.userId,
    required this.userData,
    required this.adminService,
  });

  @override
  _EditUserDialogState createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<_EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _jobController;
  late TextEditingController _nidController;
  late TextEditingController _emergencyContactController;
  
  String _selectedGender = 'Male';
  String _selectedUserType = 'User';
  bool _isVerified = false;
  bool _isAdmin = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: widget.userData['name'] ?? '');
    _emailController = TextEditingController(text: widget.userData['email'] ?? '');
    _phoneController = TextEditingController(text: widget.userData['phone'] ?? '');
    _addressController = TextEditingController(text: widget.userData['address'] ?? '');
    _jobController = TextEditingController(text: widget.userData['job'] ?? '');
    _nidController = TextEditingController(text: widget.userData['nid'] ?? '');
    _emergencyContactController = TextEditingController(text: widget.userData['emergencyContact'] ?? '');
    
    _selectedGender = widget.userData['gender'] ?? 'Male';
    _selectedUserType = widget.userData['userType'] ?? 'User';
    _isVerified = widget.userData['isVerified'] ?? false;
    _isAdmin = widget.userData['isAdmin'] ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _jobController.dispose();
    _nidController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue[300]),
                  SizedBox(width: 12),
                  Text(
                    'Edit User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            
            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User ID (Read-only)
                      _buildInfoCard('User ID', widget.userId),
                      SizedBox(height: 16),
                      
                      // Basic Information
                      Text(
                        'Basic Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12),
                      
                      _buildTextField('Name', _nameController, Icons.person, true),
                      SizedBox(height: 12),
                      _buildTextField('Email', _emailController, Icons.email, true),
                      SizedBox(height: 12),
                      _buildTextField('Phone', _phoneController, Icons.phone, false),
                      SizedBox(height: 12),
                      _buildTextField('Address', _addressController, Icons.location_on, false),
                      SizedBox(height: 12),
                      
                      // Gender Dropdown
                      _buildDropdown(
                        'Gender',
                        _selectedGender,
                        ['Male', 'Female', 'Other'],
                        (value) => setState(() => _selectedGender = value!),
                        Icons.person_outline,
                      ),
                      SizedBox(height: 16),
                      
                      // Professional Information
                      Text(
                        'Professional Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12),
                      
                      _buildTextField('Job/Occupation', _jobController, Icons.work, false),
                      SizedBox(height: 12),
                      _buildTextField('NID/ID Number', _nidController, Icons.badge, false),
                      SizedBox(height: 12),
                      _buildTextField('Emergency Contact', _emergencyContactController, Icons.emergency, false),
                      SizedBox(height: 16),
                      
                      // User Settings
                      Text(
                        'User Settings',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12),
                      
                      _buildDropdown(
                        'User Type',
                        _selectedUserType,
                        ['User', 'Premium', 'VIP', 'Admin'],
                        (value) => setState(() => _selectedUserType = value!),
                        Icons.category,
                      ),
                      SizedBox(height: 12),
                      
                      _buildSwitchTile(
                        'Verified User',
                        'Mark this user as verified',
                        _isVerified,
                        (value) => setState(() => _isVerified = value),
                        Icons.verified,
                      ),
                      
                      _buildSwitchTile(
                        'Admin Privileges',
                        'Grant administrative access',
                        _isAdmin,
                        (value) => setState(() => _isAdmin = value),
                        Icons.admin_panel_settings,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Action Buttons
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey[600]!),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[300]),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Save Changes',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[300], size: 20),
          SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey[400]),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, bool required) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label + (required ? ' *' : ''),
        labelStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: Icon(icon, color: Colors.grey[400]),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.blue[400]!),
        ),
      ),
      validator: required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label is required';
              }
              return null;
            }
          : null,
    );
  }

  Widget _buildDropdown(String label, String value, List<String> options, 
      void Function(String?) onChanged, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[600]!),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(icon, color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        dropdownColor: const Color(0xFF1A1A1A),
        style: TextStyle(color: Colors.white),
        items: options.map((String option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, 
      void Function(bool) onChanged, IconData icon) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: SwitchListTile(
        title: Text(title, style: TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400])),
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon, color: Colors.grey[400]),
        activeColor: Colors.blue[400],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'job': _jobController.text.trim(),
        'nid': _nidController.text.trim(),
        'emergencyContact': _emergencyContactController.text.trim(),
        'gender': _selectedGender,
        'userType': _selectedUserType,
        'isVerified': _isVerified,
        'isAdmin': _isAdmin,
        'role': _isAdmin ? 'admin' : 'user',
      };

      final success = await widget.adminService.updateUser(widget.userId, updatedData);
      
      if (success) {
        await widget.adminService.addSystemLog(
          'Admin updated user: ${_nameController.text.trim()} (ID: ${widget.userId})',
          'info'
        );
        
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User updated successfully'),
            backgroundColor: Colors.green[600],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update user'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating user: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}