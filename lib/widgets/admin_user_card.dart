import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUserCard extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onVerify;
  final VoidCallback onFaceTime;
  final VoidCallback onMakeAdmin;

  const AdminUserCard({
    Key? key,
    required this.userData,
    required this.userId,
    required this.onEdit,
    required this.onDelete,
    required this.onVerify,
    required this.onFaceTime,
    required this.onMakeAdmin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isVerified = userData['isVerified'] ?? false;
    // Removed isBlocked since we're using FaceTime instead of block
    final userType = userData['userType'] ?? 'Unknown';
    final lastSeen = userData['lastSeen'];
    final isOnline = _isUserOnline(lastSeen);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey[800]!,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // User Info Section
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // Profile Picture
                Stack(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.blue[300],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    if (isOnline)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.green[300],
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF2A2A2A), width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                
                SizedBox(width: 16),
                
                // User Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            userData['name'] ?? 'Unknown User',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          if (isVerified)
                            Icon(
                              Icons.verified,
                              color: Colors.blue[300],
                              size: 20,
                            ),
                          // Removed block icon since we're using FaceTime
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        userData['email'] ?? 'No email',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getUserTypeColor(userType).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getUserTypeColor(userType),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              userType,
                              style: TextStyle(
                                color: _getUserTypeColor(userType),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isOnline 
                                  ? Colors.green[300]!.withOpacity(0.1)
                                  : Colors.grey[600]!.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isOnline ? Colors.green[300]! : Colors.grey[600]!,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isOnline ? 'Online' : 'Offline',
                              style: TextStyle(
                                color: isOnline ? Colors.green[300] : Colors.grey[400],
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // More Options
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.grey[400]),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                        break;
                      case 'verify':
                        onVerify();
                        break;
                      case 'facetime':
                        onFaceTime();
                        break;
                                           case 'delete':
                       onDelete();
                       break;
                     case 'make_admin':
                       onMakeAdmin();
                       break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: Colors.blue[300], size: 20),
                          SizedBox(width: 8),
                          Text('Edit User'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'verify',
                      child: Row(
                        children: [
                          Icon(
                            isVerified ? Icons.verified_user : Icons.verified_user_outlined,
                            color: isVerified ? Colors.green[300] : Colors.orange[300],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(isVerified ? 'Unverify' : 'Verify'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'facetime',
                      child: Row(
                        children: [
                          Icon(
                            Icons.videocam,
                            color: Colors.blue[300],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text('FaceTime Call'),
                        ],
                      ),
                    ),
                                         PopupMenuItem(
                       value: 'delete',
                       child: Row(
                         children: [
                           Icon(Icons.delete, color: Colors.red[300], size: 20),
                           SizedBox(width: 8),
                           Text('Delete User'),
                         ],
                       ),
                     ),
                     if (!(userData['isAdmin'] ?? false))
                       PopupMenuItem(
                         value: 'make_admin',
                         child: Row(
                           children: [
                             Icon(Icons.admin_panel_settings, color: Colors.purple[300], size: 20),
                             SizedBox(width: 8),
                             Text('Make Admin'),
                           ],
                         ),
                       ),
                  ],
                ),
              ],
            ),
          ),
          
          // Additional Info Section
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                _buildInfoItem(
                  icon: Icons.phone,
                  label: 'Phone',
                  value: userData['phone'] ?? 'Not provided',
                ),
                SizedBox(width: 24),
                _buildInfoItem(
                  icon: Icons.location_on,
                  label: 'Location',
                  value: userData['address'] ?? 'Not provided',
                ),
                SizedBox(width: 24),
                _buildInfoItem(
                  icon: Icons.access_time,
                  label: 'Joined',
                  value: _formatTimestamp(userData['createdAt']),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.grey[400],
            size: 16,
          ),
          SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 10,
                  ),
                ),
                Text(
                  value.length > 15 ? '${value.substring(0, 15)}...' : value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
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

  Color _getUserTypeColor(String userType) {
    switch (userType.toLowerCase()) {
      case 'passenger':
        return Colors.blue[300]!;
      case 'driver':
        return Colors.green[300]!;
      case 'admin':
        return Colors.purple[300]!;
      default:
        return Colors.grey[400]!;
    }
  }

  bool _isUserOnline(dynamic lastSeen) {
    if (lastSeen == null) return false;
    
    DateTime lastSeenTime;
    if (lastSeen is Timestamp) {
      lastSeenTime = lastSeen.toDate();
    } else {
      return false;
    }
    
    final now = DateTime.now();
    final difference = now.difference(lastSeenTime);
    
    // Consider user online if they were active in the last 5 minutes
    return difference.inMinutes < 5;
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown';
    
    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else {
      return 'Unknown';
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