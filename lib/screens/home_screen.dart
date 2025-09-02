import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/marathon_service.dart';
import '../services/admin_chat_service.dart';
import '../services/chat_service.dart';
import '../services/ai_safety_service.dart';
import '../models/marathon.dart';
import '../drawer/settings_page.dart';
import '../drawer/about_us_page.dart';
import '../drawer/faqs_page.dart';
import 'view_requests_map_screen.dart';
import 'marathon_list_screen.dart';
import 'create_marathon_screen.dart';
import 'chat_room_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final MarathonService _marathonService = MarathonService();
  List<Marathon> _upcomingMarathons = [];
  bool _isLoadingMarathons = true;

  @override
  void initState() {
    super.initState();
    _loadUpcomingMarathons();
  }

  Future<void> _loadUpcomingMarathons() async {
    try {
      print('Loading upcoming marathons...');
      // First try to get all marathons to see if there are any
      final allMarathons = await _marathonService.getAllMarathons();
      print('Loaded ${allMarathons.length} total marathons');
      
      // Then get upcoming marathons
      final upcomingMarathons = await _marathonService.getUpcomingMarathons();
      print('Loaded ${upcomingMarathons.length} upcoming marathons');
      
      // If no marathons exist, create a sample one for testing
      if (allMarathons.isEmpty) {
        print('No marathons found, creating sample marathon...');
        await _createSampleMarathon();
        // Reload after creating sample
        final newMarathons = await _marathonService.getAllMarathons();
        setState(() {
          _upcomingMarathons = newMarathons.take(3).toList();
          _isLoadingMarathons = false;
        });
      } else {
        setState(() {
          // Use upcoming marathons if available, otherwise use all marathons
          _upcomingMarathons = upcomingMarathons.isNotEmpty 
              ? upcomingMarathons.take(3).toList()
              : allMarathons.take(3).toList();
          _isLoadingMarathons = false;
        });
      }
      print('Set ${_upcomingMarathons.length} marathons to display');
    } catch (e) {
      print('Error loading marathons: $e');
      setState(() {
        _isLoadingMarathons = false;
      });
    }
  }

  Future<void> _createSampleMarathon() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      final sampleMarathon = Marathon(
        id: '',
        title: 'Sample City Run',
        description: 'A fun 5K run through the city center',
        distance: '5K',
        date: DateTime.now().add(Duration(days: 7)),
        location: 'Central Park',
        organizerId: user.uid,
        organizerName: user.email ?? 'Sample Organizer',
        maxParticipants: 50,
        registrationFee: 10.0,
        category: 'Road',
        createdAt: DateTime.now(),
      );

      await _marathonService.createMarathon(sampleMarathon);
      print('Sample marathon created successfully');
      
      // Refresh the marathons list
      _loadUpcomingMarathons();
    } catch (e) {
      print('Error creating sample marathon: $e');
    }
  }

  Future<void> _joinMarathon(String marathonId) async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      await _marathonService.joinMarathon(marathonId, user.uid);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully joined marathon!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadUpcomingMarathons(); // Reload data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error joining marathon: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showParticipants(Marathon marathon) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: EdgeInsets.all(20),
          child: Column(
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
              Text(
                '${marathon.title} - Participants',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                '${marathon.currentParticipants}/${marathon.maxParticipants} participants',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 20),
              if (marathon.participants.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          color: Colors.grey[500],
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No participants yet',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Be the first to join!',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _marathonService.getParticipantDetails(marathon.participants),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: CircularProgressIndicator(color: Colors.blue[300]),
                        );
                      }
                      
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error loading participants',
                            style: TextStyle(color: Colors.red[300]),
                          ),
                        );
                      }
                      
                      final participants = snapshot.data ?? [];
                      
                      return ListView.builder(
                        itemCount: participants.length,
                        itemBuilder: (context, index) {
                          final participant = participants[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue[300],
                              backgroundImage: participant['profileImage'] != null 
                                ? NetworkImage(participant['profileImage']) 
                                : null,
                              child: participant['profileImage'] == null 
                                ? Icon(Icons.person, color: Colors.white)
                                : null,
                            ),
                            title: Text(
                              participant['name'],
                              style: TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              participant['email'],
                              style: TextStyle(color: Colors.grey[400], fontSize: 12),
                            ),
                            trailing: Icon(
                              Icons.check_circle,
                              color: Colors.green[300],
                              size: 20,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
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
              _buildOptionTile(
                context,
                icon: Icons.settings,
                title: 'Settings',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => SettingsPage()));
                },
              ),
              _buildOptionTile(
                context,
                icon: Icons.info,
                title: 'About Us',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => AboutUsPage()));
                },
              ),
              _buildOptionTile(
                context,
                icon: Icons.question_answer,
                title: 'FAQs',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => FAQsPage()));
                },
              ),
              Divider(color: Colors.grey[700], height: 32),
              _buildOptionTile(
                context,
                icon: Icons.exit_to_app,
                title: 'Sign Out',
                textColor: Colors.red[300],
                iconColor: Colors.red[300],
                onTap: () async {
                  Navigator.pop(context);
                  await _authService.signOut();
                  Navigator.pushReplacementNamed(context, '/auth');
                },
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.white, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    );
  }

  // Start admin chat
  Future<void> _startAdminChat() async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: CircularProgressIndicator(color: Colors.blue[300]),
        ),
      );

      final adminChatService = AdminChatService();
      final chatService = ChatService();
      
      // Initialize admin chat system (ensure admin user exists)
      await adminChatService.initializeAdminChatSystem();
      
      // Create a special admin user ID
      const String adminUserId = 'admin_support_001';
      
      // Create or get chat room with admin
      final chatRoomId = await chatService.createOrGetChatRoom(adminUserId);
      
      // Close loading dialog
      Navigator.pop(context);
      
      // Navigate to chat room
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatRoomScreen(
            chatRoomId: chatRoomId,
            otherUserId: adminUserId,
            otherUserName: 'Admin Support',
          ),
        ),
      );
    } catch (e) {
      // Close loading dialog if it's still open
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to start chat. Please try again.'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), // Dark background
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Text(
          'WomenGo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.support_agent, color: Colors.white),
            onPressed: () {
              _startAdminChat();
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1A1A1A),
        child: SafeArea(
          child: Column(
            children: [
              // Drawer indicator lines
              Container(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 25,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          width: 25,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          width: 25,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // User Profile Section
              Container(
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person,
                          color: const Color(0xFF1A1A1A), size: 20),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'User Name',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user?.email ?? 'Email',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Menu Items
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      dense: true,
                      leading:
                          Icon(Icons.settings, color: Colors.white, size: 20),
                      title: Text('Settings',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SettingsPage()));
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.info, color: Colors.white, size: 20),
                      title: Text('About Us',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AboutUsPage()));
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.question_answer,
                          color: Colors.white, size: 20),
                      title: Text('FAQs',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => FAQsPage()));
                      },
                    ),
                    Divider(color: Colors.grey[700], height: 1),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.exit_to_app,
                          color: Colors.red[300], size: 20),
                      title: Text('Sign Out',
                          style:
                              TextStyle(color: Colors.red[300], fontSize: 14)),
                      onTap: () async {
                        Navigator.pop(context);
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushReplacementNamed(context, '/auth');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Create Request Button (replacing search bar)
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/map');
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[300]!, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add_location,
                          color: Colors.blue[300], size: 24),
                      SizedBox(width: 12),
                      Text(
                        'Create Request',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios,
                          color: Colors.blue[300], size: 16),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // View Request Button
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ViewRequestsMapScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[300]!, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.map, color: Colors.green[300], size: 24),
                      SizedBox(width: 12),
                      Text(
                        'View Requests',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios,
                          color: Colors.green[300], size: 16),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // AI Safety Dashboard Button
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/ai_dashboard');
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple[300]!, width: 1),
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple[900]!.withOpacity(0.3),
                        Colors.blue[900]!.withOpacity(0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple[300]!.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.psychology, color: Colors.purple[300], size: 24),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Safety Assistant',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Get personalized safety suggestions',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios,
                          color: Colors.purple[300], size: 16),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Section Header - Changed to Join Marathon
              Text(
                'Join Marathon',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 16),

              // Marathon Cards
              Builder(
                builder: (context) {
                  print('Building marathon section: isLoading=$_isLoadingMarathons, count=${_upcomingMarathons.length}');
                  return _isLoadingMarathons
                      ? Center(
                          child: CircularProgressIndicator(color: Colors.blue[300]),
                        )
                      : _upcomingMarathons.isEmpty
                      ? Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey[600]!, width: 1),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.directions_run,
                                color: Colors.grey[400],
                                size: 48,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No upcoming marathons',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Be the first to create one!',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ..._upcomingMarathons.map((marathon) => _buildMarathonCard(marathon)),
                              // Add "View All" card
                              Container(
                                width: 200,
                                margin: EdgeInsets.only(left: 16),
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A2A2A),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.blue[300]!, width: 1),
                                ),
                                                                 child: GestureDetector(
                                   onTap: () async {
                                     await Navigator.push(
                                       context,
                                       MaterialPageRoute(
                                         builder: (context) => MarathonListScreen(),
                                       ),
                                     );
                                     _loadUpcomingMarathons();
                                   },
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_forward,
                                        color: Colors.blue[300],
                                        size: 40,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'View All',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'See all marathons',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                },
              ),

              SizedBox(height: 24),

              // Temporary test button - remove this later
              if (_upcomingMarathons.isEmpty)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 16),
                  child: ElevatedButton(
                    onPressed: _createSampleMarathon,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[600],
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Create Test Marathon',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              // Quick Actions Section
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateMarathonScreen(),
                          ),
                        );
                        // Reload marathons if a new one was created
                        if (result == true) {
                          _loadUpcomingMarathons();
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.purple[300]!, width: 1),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_run,
                              color: Colors.purple[300],
                              size: 32,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Create Marathon',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/emergency-call');
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[300]!, width: 1),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.emergency,
                              color: Colors.red[300],
                              size: 32,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Emergency Call',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMarathonCard(Marathon marathon) {
    Color categoryColor;
    IconData categoryIcon;

    switch (marathon.category.toLowerCase()) {
      case 'road':
        categoryColor = Colors.blue[300]!;
        categoryIcon = Icons.directions_run;
        break;
      case 'trail':
        categoryColor = Colors.green[300]!;
        categoryIcon = Icons.forest;
        break;
      case 'charity':
        categoryColor = Colors.pink[300]!;
        categoryIcon = Icons.favorite;
        break;
      case 'competitive':
        categoryColor = Colors.orange[300]!;
        categoryIcon = Icons.emoji_events;
        break;
      default:
        categoryColor = Colors.grey[300]!;
        categoryIcon = Icons.directions_run;
    }

    final isJoined = marathon.participants.contains(_authService.currentUser?.uid);
    final isPast = marathon.date.isBefore(DateTime.now());

    return Container(
      width: 200,
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: categoryColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Color(0xFF3A3A3A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(
                categoryIcon,
                color: categoryColor,
                size: 32,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            marathon.title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          Text(
            '${marathon.distance} • ${_formatDate(marathon.date)}',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 11,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '${marathon.currentParticipants}/${marathon.maxParticipants} participants',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 10,
            ),
          ),
          SizedBox(height: 12),
          // Join Button
          if (!isPast) ...[
            SizedBox(
              width: double.infinity,
              height: 32,
              child: ElevatedButton(
                onPressed: isJoined ? null : () => _joinMarathon(marathon.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isJoined ? Colors.grey[600] : categoryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isJoined ? 'Joined' : 'Join',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8),
          ],
          // Show Participants Button
          SizedBox(
            width: double.infinity,
            height: 32,
            child: OutlinedButton(
              onPressed: () => _showParticipants(marathon),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: categoryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Show Participants',
                style: TextStyle(
                  color: categoryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
