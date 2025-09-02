import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/marathon.dart';
import '../services/marathon_service.dart';
import 'create_marathon_screen.dart';

class MarathonListScreen extends StatefulWidget {
  @override
  _MarathonListScreenState createState() => _MarathonListScreenState();
}

class _MarathonListScreenState extends State<MarathonListScreen>
    with SingleTickerProviderStateMixin {
  final MarathonService _marathonService = MarathonService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late TabController _tabController;
  List<Marathon> _allMarathons = [];
  List<Marathon> _joinedMarathons = [];
  List<Marathon> _myMarathons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMarathons();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMarathons() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final allMarathons = await _marathonService.getAllMarathons();
      final joinedMarathons = await _marathonService.getJoinedMarathons(user.uid);
      final myMarathons = await _marathonService.getMarathonsByOrganizer(user.uid);

      setState(() {
        _allMarathons = allMarathons;
        _joinedMarathons = joinedMarathons;
        _myMarathons = myMarathons;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading marathons: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _joinMarathon(String marathonId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _marathonService.joinMarathon(marathonId, user.uid);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully joined marathon!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadMarathons(); // Reload data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error joining marathon: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _leaveMarathon(String marathonId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _marathonService.leaveMarathon(marathonId, user.uid);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully left marathon'),
          backgroundColor: Colors.orange,
        ),
      );

      _loadMarathons(); // Reload data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error leaving marathon: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'road':
        return Colors.blue[300]!;
      case 'trail':
        return Colors.green[300]!;
      case 'charity':
        return Colors.pink[300]!;
      case 'competitive':
        return Colors.orange[300]!;
      default:
        return Colors.grey[300]!;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'road':
        return Icons.directions_run;
      case 'trail':
        return Icons.forest;
      case 'charity':
        return Icons.favorite;
      case 'competitive':
        return Icons.emoji_events;
      default:
        return Icons.directions_run;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          'Marathons',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadMarathons,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue[300],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey[400],
          tabs: [
            Tab(text: 'All Marathons'),
            Tab(text: 'Joined'),
            Tab(text: 'My Events'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMarathonList(_allMarathons, 'all'),
          _buildMarathonList(_joinedMarathons, 'joined'),
          _buildMarathonList(_myMarathons, 'my'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateMarathonScreen()),
          );
          _loadMarathons(); // Reload after creating
        },
        backgroundColor: Colors.blue[600],
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildMarathonList(List<Marathon> marathons, String type) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: Colors.blue[300]),
      );
    }

    if (marathons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'all' ? Icons.directions_run : 
              type == 'joined' ? Icons.check_circle : Icons.event,
              color: Colors.grey[600],
              size: 64,
            ),
            SizedBox(height: 16),
            Text(
              type == 'all' ? 'No marathons available' :
              type == 'joined' ? 'You haven\'t joined any marathons' :
              'You haven\'t created any marathons',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
              ),
            ),
            if (type == 'all') ...[
              SizedBox(height: 8),
              Text(
                'Be the first to create one!',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: marathons.length,
      itemBuilder: (context, index) {
        final marathon = marathons[index];
        final isJoined = marathon.participants.contains(_auth.currentUser?.uid);
        final isOrganizer = marathon.organizerId == _auth.currentUser?.uid;
        final isPast = marathon.date.isBefore(DateTime.now());

        return Container(
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getCategoryColor(marathon.category).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Header with category and status
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getCategoryColor(marathon.category).withOpacity(0.1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getCategoryIcon(marathon.category),
                      color: _getCategoryColor(marathon.category),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            marathon.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${marathon.distance} • ${marathon.category}',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPast ? Colors.red[300] : Colors.green[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isPast ? 'PAST' : marathon.status.toUpperCase(),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      marathon.description,
                      style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 12),
                    
                    // Details row
                    Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.grey[400], size: 16),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            marathon.location,
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Icon(Icons.access_time, color: Colors.grey[400], size: 16),
                        SizedBox(width: 4),
                        Text(
                          '${_formatDate(marathon.date)} at ${_formatTime(marathon.date)}',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 8),
                    
                    // Participants and fee
                    Row(
                      children: [
                        Icon(Icons.people, color: Colors.grey[400], size: 16),
                        SizedBox(width: 4),
                        Text(
                          '${marathon.currentParticipants}/${marathon.maxParticipants}',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.attach_money, color: Colors.grey[400], size: 16),
                        SizedBox(width: 4),
                        Text(
                          '\$${marathon.registrationFee.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Organizer
                    Row(
                      children: [
                        Icon(Icons.person, color: Colors.grey[400], size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Organized by ${marathon.organizerName}',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action buttons
              if (!isPast && type != 'my') ...[
                Divider(color: Colors.grey[700], height: 1),
                Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (isOrganizer) ...[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // TODO: Navigate to edit marathon screen
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[600],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Edit',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isJoined ? null : () => _joinMarathon(marathon.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isJoined ? Colors.grey[600] : Colors.blue[600],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              isJoined ? 'Joined' : 'Join Now',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        if (isJoined) ...[
                          SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _leaveMarathon(marathon.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[600],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Leave',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

