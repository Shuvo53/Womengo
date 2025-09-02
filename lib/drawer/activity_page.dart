import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:location/location.dart';
import 'dart:math';
import '../screens/user_profile_screen.dart';

class ActivityPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  
  const ActivityPage({super.key, this.onBackToHome});
  
  @override
  _ActivityPageState createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Location _location = Location();
  late TabController _tabController;

  int _totalRequests = 0;
  int _completedRequests = 0;
  // Removed _activeRequests and _totalDistance

  // For Nearby Requests, use user's selected starting point
  Map<String, double>? _userStartPoint;



  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserStartPoint();
    // _loadNearbyRequests(); // Load requests immediately - REMOVED
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if we should switch to nearby tab (e.g., after rejecting a request)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        if (args['switchToNearby'] == true) {
          _tabController.animateTo(1); // Switch to nearby requests tab
        }
      }
    });
  }

  void _switchToNearbyTab() {
    _tabController.animateTo(1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          'Activity Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onBackToHome ?? () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey[400],
          tabs: [
            Tab(text: 'My Requests'),
            Tab(text: 'Nearby Requests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyRequestsTab(),
          _buildNearbyRequestsTab(),
        ],
      ),
    );
  }

  Widget _buildMyRequestsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Cards
          _buildStatisticsSectionStream(),
          SizedBox(height: 24),

          // Recent Activity Header
          Text(
            'Recent Activity',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),

          // Requests List
          _buildMyRequestsList(),
        ],
      ),
    );
  }

  Widget _buildStatisticsSectionStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('walking_requests')
          .where('userId', isEqualTo: _auth.currentUser?.uid ?? '')
          .snapshots(),
      builder: (context, snapshot) {
        int totalRequests = 0;
        int completedRequests = 0;

        if (snapshot.hasData) {
          totalRequests = snapshot.data!.docs.length;
          completedRequests = snapshot.data!.docs
              .where((doc) =>
                  (doc.data() as Map<String, dynamic>?)?['status'] ==
                  'completed')
              .length;
          
          print('Activity Page - Total Requests: $totalRequests, Completed: $completedRequests');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Statistics',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            // Statistics Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Requests',
                    totalRequests.toString(),
                    Icons.list_alt,
                    Colors.blue[300]!,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildCompletedRequestsCard(),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Separate StreamBuilder for completed requests to ensure real-time updates
  Widget _buildCompletedRequestsCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('walking_requests')
          .where('userId', isEqualTo: _auth.currentUser?.uid ?? '')
          .where('status', isEqualTo: 'completed')
          .snapshots(),
      builder: (context, snapshot) {
        int completedCount = 0;
        if (snapshot.hasData) {
          completedCount = snapshot.data!.docs.length;
          print('Activity Page - Created Completed Requests: $completedCount');
        } else if (snapshot.hasError) {
          print('Activity Page - Error loading completed requests: ${snapshot.error}');
        }
        
        return Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[300]!.withOpacity(0.3), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[300], size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Completed',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                completedCount.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMyRequestsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('walking_requests')
          .where('userId', isEqualTo: _auth.currentUser?.uid)
          .orderBy('createdAt', descending: true)
          .limit(10)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading requests',
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please try again later',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading requests...',
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(
            'No requests yet',
            'Create your first walking request to get started',
            Icons.add_location,
          );
        }

        final requests = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index].data() as Map<String, dynamic>;
            return _buildRequestCard(request, true);
          },
        );
      },
    );
  }

  Widget _buildNearbyRequestsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Cards for Other Users Requests
          _buildOtherUsersStatisticsSection(),
          SizedBox(height: 24),

          // Recent Activity Header
          Text(
            'Nearby Requests (≤1km)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),

          // Requests List
          _buildOtherUsersRequestsList(),
        ],
      ),
    );
  }

  Widget _buildOtherUsersStatisticsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('walking_requests').snapshots(),
      builder: (context, snapshot) {
        int nearbyRequests = 0;

        if (snapshot.hasData) {
          // Filter for pending requests from other users
          final otherUserRequests = snapshot.data!.docs.where((doc) {
            final request = doc.data() as Map<String, dynamic>;
            return request['userId'] != _auth.currentUser?.uid &&
                request['status'] == 'pending';
          }).toList();

          // Count requests within 1km if user has location data
          if (_userStartPoint != null) {
            for (var doc in otherUserRequests) {
              final request = doc.data() as Map<String, dynamic>;
              final requestLocation = request['location'];
              final requestFromLocation = request['fromLocation'];

              double? requestLat;
              double? requestLng;

              if (requestLocation != null &&
                  requestLocation['latitude'] != null &&
                  requestLocation['longitude'] != null) {
                requestLat = requestLocation['latitude'].toDouble();
                requestLng = requestLocation['longitude'].toDouble();
              } else if (requestFromLocation != null &&
                  requestFromLocation is GeoPoint) {
                requestLat = requestFromLocation.latitude;
                requestLng = requestFromLocation.longitude;
              }

              if (requestLat != null && requestLng != null) {
                final distance = _calculateDistance(
                  _userStartPoint!['latitude']!,
                  _userStartPoint!['longitude']!,
                  requestLat,
                  requestLng,
                );
                if (distance <= 1.0) {
                  nearbyRequests++;
                }
              }
            }
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nearby Requests',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            // Single Statistics Card for Nearby Requests
            _buildStatCard(
              'Nearby (≤1km)',
              nearbyRequests.toString(),
              Icons.location_on,
              Colors.green[300]!,
            ),
          ],
        );
      },
    );
  }

  Widget _buildOtherUsersRequestsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('walking_requests').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('Error in StreamBuilder: ${snapshot.error}');
          print('Error details: ${snapshot.error.toString()}');
          return Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading requests',
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please try again later',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Debug: ${snapshot.error.toString()}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading requests...',
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(
            'No requests from other users',
            'No pending walking requests found from other users',
            Icons.people_outline,
          );
        }

        // Filter out current user's requests
        final otherUserRequests = snapshot.data!.docs.where((doc) {
          final request = doc.data() as Map<String, dynamic>;
          return request['userId'] != _auth.currentUser?.uid &&
              request['status'] == 'pending';
        }).toList();

        if (otherUserRequests.isEmpty) {
          return _buildEmptyState(
            'No requests from other users',
            'No pending walking requests found from other users',
            Icons.people_outline,
          );
        }

        // Filter for nearby requests only (≤1km)
        List<QueryDocumentSnapshot> filteredRequests = [];
        if (_userStartPoint != null) {
          filteredRequests = otherUserRequests.where((doc) {
            final request = doc.data() as Map<String, dynamic>;
            final requestLocation = request['location'];
            final requestFromLocation = request['fromLocation'];

            double? requestLat;
            double? requestLng;

            if (requestLocation != null &&
                requestLocation['latitude'] != null &&
                requestLocation['longitude'] != null) {
              requestLat = requestLocation['latitude'].toDouble();
              requestLng = requestLocation['longitude'].toDouble();
            } else if (requestFromLocation != null &&
                requestFromLocation is GeoPoint) {
              requestLat = requestFromLocation.latitude;
              requestLng = requestFromLocation.longitude;
            }

            if (requestLat != null && requestLng != null) {
              final distance = _calculateDistance(
                _userStartPoint!['latitude']!,
                _userStartPoint!['longitude']!,
                requestLat,
                requestLng,
              );
              return distance <= 1.0;
            }
            return false;
          }).toList();
        }

        if (filteredRequests.isEmpty) {
          return _buildEmptyState(
            'No nearby requests',
            'No requests found within 1km of your location',
            Icons.location_off,
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: filteredRequests.length,
          itemBuilder: (context, index) {
            final request =
                filteredRequests[index].data() as Map<String, dynamic>;
            // Add the document ID to the request data
            request['id'] = filteredRequests[index].id;
            return _buildRequestCard(request, false); // false = not my request
          },
        );
      },
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request, bool isMyRequest) {
    final status = request['status'] ?? 'pending';
    final from = request['from'] ?? 'Unknown';
    final to = request['to'] ?? 'Unknown';
    final startTime = request['startTime'];
    final endTime = request['endTime'];
    final createdAt = request['createdAt'];

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'completed':
        statusColor = Colors.green[300]!;
        statusIcon = Icons.check_circle;
        break;
      case 'active':
        statusColor = Colors.blue[300]!;
        statusIcon = Icons.pending;
        break;
      case 'cancelled':
        statusColor = Colors.red[300]!;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.orange[300]!;
        statusIcon = Icons.schedule;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 20),
              SizedBox(width: 8),
              Text(
                status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              if (!isMyRequest)
                GestureDetector(
                  onTap: () async {
                    // Validate that we have the required data
                    final userId = request['userId'] ?? '';
                    final requestId = request['id'] ?? '';

                    print('Debug - userId: $userId');
                    print('Debug - requestId: $requestId');
                    print('Debug - full request data: $request');
                    print('Debug - request keys: ${request.keys.toList()}');

                    if (userId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: User ID is missing'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (requestId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: Request ID is missing'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserProfileScreen(
                          userId: userId,
                          requestId: requestId,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.purple[300],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'View Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '$from → $to',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, color: Colors.grey[400], size: 16),
              SizedBox(width: 4),
              Text(
                '${_formatTime(startTime)} - ${_formatTime(endTime)}',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.grey[400], size: 16),
              SizedBox(width: 4),
              Text(
                _formatDate(createdAt),
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(32),
        margin: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                icon,
                color: Colors.grey[400],
                size: 48,
              ),
            ),
            SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(
                color: const Color(0xFF1A1A1A),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(dynamic timeData) {
    try {
      DateTime dateTime;
      if (timeData is Timestamp) {
        dateTime = timeData.toDate();
      } else if (timeData is String) {
        dateTime = DateTime.parse(timeData);
      } else {
        return '--:--';
      }
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '--:--';
    }
  }

  String _formatDate(dynamic dateData) {
    try {
      DateTime dateTime;
      if (dateData is Timestamp) {
        dateTime = dateData.toDate();
      } else if (dateData is String) {
        dateTime = DateTime.parse(dateData);
      } else {
        return 'Unknown';
      }
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return 'Unknown';
    }
  }

  Future<void> _loadUserStartPoint() async {
    try {
      print('Loading user start point for user: ${_auth.currentUser?.uid}');

      // Get user's most recent walking request to find their starting point
      final userRequests = await _firestore
          .collection('walking_requests')
          .where('userId', isEqualTo: _auth.currentUser?.uid ?? '')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      print('Found ${userRequests.docs.length} user requests');

      if (userRequests.docs.isNotEmpty) {
        final userRequest = userRequests.docs.first.data();
        print('User request data: $userRequest');

        // Check for location field (from requests_screen)
        final location = userRequest['location'];
        // Check for fromLocation field (from map_screen)
        final fromLocation = userRequest['fromLocation'];

        if (location != null &&
            location['latitude'] != null &&
            location['longitude'] != null) {
          _userStartPoint = {
            'latitude': location['latitude'].toDouble(),
            'longitude': location['longitude'].toDouble(),
          };
          print('Using location field for user start point: $_userStartPoint');
        } else if (fromLocation != null) {
          // Handle GeoPoint format from map_screen
          if (fromLocation is GeoPoint) {
            _userStartPoint = {
              'latitude': fromLocation.latitude,
              'longitude': fromLocation.longitude,
            };
            print(
                'Using fromLocation GeoPoint for user start point: $_userStartPoint');
          } else {
            print(
                'fromLocation is not a GeoPoint: ${fromLocation.runtimeType}');
          }
        } else {
          print('No location data found in user request');
        }
      } else {
        print('No user requests found');
      }
    } catch (e) {
      print('Error loading user start point: $e');
    }
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  void _viewUserProfile(String userId, String requestId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfileScreen(
          userId: userId,
          requestId: requestId,
        ),
      ),
    );
  }
}
