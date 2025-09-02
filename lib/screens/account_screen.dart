import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../drawer/settings_page.dart';
import '../drawer/about_us_page.dart';
// import '../drawer/faqs_page.dart';
// import '../drawer/activity_page.dart';
import 'admin_auth_screen.dart';
import 'chat_room_screen.dart';
import '../services/chat_service.dart';
import '../services/admin_chat_service.dart';

class AccountScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  
  const AccountScreen({super.key, this.onBackToHome});
  
  @override
  _AccountScreenState createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final user = FirebaseAuth.instance.currentUser;
  
  // Controllers for edit profile
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emergencyContactController = TextEditingController();
  
  String _selectedGender = 'Female';
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();
        
        if (userDoc.exists) {
          _userData = userDoc.data() as Map<String, dynamic>;
          _nameController.text = _userData!['name'] ?? '';
          _phoneController.text = _userData!['phone'] ?? '';
          _nidController.text = _userData!['nid'] ?? '';
          _jobController.text = _userData!['job'] ?? '';
          _addressController.text = _userData!['address'] ?? '';
          _emergencyContactController.text = _userData!['emergencyContact'] ?? '';
          _selectedGender = _userData!['gender'] ?? 'Female';
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _nidController.dispose();
    _jobController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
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
          'Account',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              _showEditProfileDialog(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blue[300]!, width: 1),
                ),
                child: Column(
                  children: [
                    // Profile Picture
                    Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.blue[300],
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue[300]!.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.blue[300],
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF2A2A2A), width: 3),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // User Name
                    Text(
                      _isLoading ? 'Loading...' : (_userData?['name'] ?? user?.displayName ?? 'User Name'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    
                    // Email
                    Text(
                      user?.email ?? 'user@example.com',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Account Status - Show verification status
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: (_userData?['isVerified'] == true) ? Colors.green[300] : Colors.orange[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        (_userData?['isVerified'] == true) ? 'Verified User' : 'Not Verified',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24),
              
              // Account Statistics
              Text(
                'Account Statistics',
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
                    child: _buildRequestsStatCard(),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildCompletedStatCard(),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.star,
                      title: 'Rating',
                      value: '4.8',
                      color: Colors.orange[300]!,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 32),
              
              // Account Options
              Text(
                'Account Options',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              
              _buildOptionTile(
                icon: Icons.person_outline,
                title: 'Edit Profile',
                subtitle: 'Update your personal information',
                onTap: () {
                  _showEditProfileDialog(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Manage your notification preferences',
                onTap: () {
                  _showNotificationSettings(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.security,
                title: 'Privacy & Security',
                subtitle: 'Manage your privacy settings',
                onTap: () {
                  _showPrivacySettings(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.location_on_outlined,
                title: 'Location Services',
                subtitle: 'Manage location permissions',
                onTap: () {
                  _showLocationSettings(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.language,
                title: 'Language & Region',
                subtitle: 'Change app language and region',
                onTap: () {
                  _showLanguageSettings(context);
                },
              ),
              
              SizedBox(height: 24),
              
              // Support & Help
              Text(
                'Support & Help',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              
              _buildOptionTile(
                icon: Icons.help_outline,
                title: 'Help Center',
                subtitle: 'Get help and find answers',
                onTap: () {
                  _showHelpCenter(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.contact_support,
                title: 'Contact Support',
                subtitle: 'Get in touch with our support team',
                onTap: () {
                  _showContactSupport(context);
                },
              ),
              
              _buildOptionTile(
                icon: Icons.info_outline,
                title: 'About Us',
                subtitle: 'Learn more about Womengo',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AboutUsPage()));
                },
              ),
              
              _buildOptionTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'App settings and preferences',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage()));
                },
              ),
              
              // Admin Panel Access (only for admin users)
              if (_userData?['isAdmin'] == true || _userData?['role'] == 'admin')
                _buildOptionTile(
                  icon: Icons.admin_panel_settings,
                  title: 'Admin Panel',
                  subtitle: 'Manage platform and users',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AdminAuthScreen()));
                  },
                ),
              
              // Temporary Admin Setup Button (remove after setup)
              _buildOptionTile(
                icon: Icons.admin_panel_settings,
                title: 'Setup Admin Access',
                subtitle: 'Grant admin privileges to current user',
                onTap: () {
                  _setupAdminAccess();
                },
              ),
              
              SizedBox(height: 24),
              
              // Sign Out Button
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushReplacementNamed(context, '/auth');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Sign Out',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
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
          ),
        ],
      ),
    );
  }

  // Build Requests Stat Card with real-time data
  Widget _buildRequestsStatCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('walking_requests')
          .where('userId', isEqualTo: user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        int requestCount = 0;
        if (snapshot.hasData) {
          requestCount = snapshot.data!.docs.length;
          print('Account Screen - Total Requests: $requestCount');
        }
        
        return Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue[300]!.withOpacity(0.3), width: 1),
          ),
          child: Column(
            children: [
              Icon(Icons.location_on, color: Colors.blue[300], size: 32),
              SizedBox(height: 8),
              Text(
                requestCount.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Requests',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Build Completed Stat Card with real-time data
  Widget _buildCompletedStatCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('walking_requests')
          .where('userId', isEqualTo: user?.uid)
          .where('status', isEqualTo: 'completed')
          .snapshots(),
      builder: (context, snapshot) {
        int createdCompletedCount = 0;
        if (snapshot.hasData) {
          createdCompletedCount = snapshot.data!.docs.length;
          print('Account Screen - Created Completed Requests: $createdCompletedCount');
        } else if (snapshot.hasError) {
          print('Account Screen - Error loading created completed requests: ${snapshot.error}');
        }
        
        return Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green[300]!.withOpacity(0.3), width: 1),
          ),
          child: Column(
            children: [
              Icon(Icons.check_circle, color: Colors.green[300], size: 32),
              SizedBox(height: 8),
              Text(
                createdCompletedCount.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Completed',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[300]!.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.blue[300], size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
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

  // Edit Profile Dialog
  void _showEditProfileDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.9,
              child: Column(
                children: [
                // Header
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Personal Information Section
                        _buildSectionTitle("Personal Information"),
                        
                        _buildEditTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                        ),
                        SizedBox(height: 16),
                        
                        _buildEditTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          hint: 'Enter your phone number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        SizedBox(height: 16),
                        
                        _buildEditTextField(
                          controller: _nidController,
                          label: 'NID Number',
                          hint: 'Enter your NID number',
                          icon: Icons.credit_card_outlined,
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 24),
                        
                        // Additional Information Section
                        _buildSectionTitle("Additional Information"),
                        
                        _buildEditTextField(
                          controller: _jobController,
                          label: 'Job/Profession',
                          hint: 'Enter your job or profession',
                          icon: Icons.work_outline,
                        ),
                        SizedBox(height: 16),
                        
                        _buildEditTextField(
                          controller: _addressController,
                          label: 'Address',
                          hint: 'Enter your address',
                          icon: Icons.location_on_outlined,
                        ),
                        SizedBox(height: 16),
                        
                        _buildEditTextField(
                          controller: _emergencyContactController,
                          label: 'Emergency Contact',
                          hint: 'Enter emergency contact number',
                          icon: Icons.emergency_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        SizedBox(height: 16),
                        
                        // Gender Selection
                        _buildEditDropdownField(
                          label: 'Gender',
                          icon: Icons.person_outline,
                          value: _selectedGender,
                          items: ['Female', 'Male', 'Other'],
                          onChanged: (value) {
                            setModalState(() {
                              _selectedGender = value!;
                            });
                          },
                        ),
                        SizedBox(height: 16),
                        

                        
                        SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                
                // Footer with Save Button
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: Colors.grey[400], fontSize: 16),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _saveProfile(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[300],
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Save Changes',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          },
        );
      },
    );
  }

  Future<void> _saveProfile(BuildContext context) async {
    if (user == null) return;

    try {
      // Update Firestore document
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'nid': _nidController.text.trim(),
        'job': _jobController.text.trim(),
        'address': _addressController.text.trim(),
        'emergencyContact': _emergencyContactController.text.trim(),
        'gender': _selectedGender,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update local user data
      _userData = {
        ..._userData ?? {},
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'nid': _nidController.text.trim(),
        'job': _jobController.text.trim(),
        'address': _addressController.text.trim(),
        'emergencyContact': _emergencyContactController.text.trim(),
        'gender': _selectedGender,
      };

      // Update Firebase Auth display name
      await user!.updateDisplayName(_nameController.text.trim());

      Navigator.of(context).pop();
      
      // Refresh the UI
      setState(() {});
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green[600],
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile. Please try again.'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  // Notification Settings
  void _showNotificationSettings(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notification Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              _buildSwitchTile('Emergency Alerts', true),
              _buildSwitchTile('Location Updates', false),
              _buildSwitchTile('Safety Tips', true),
              _buildSwitchTile('App Updates', false),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // Privacy Settings
  void _showPrivacySettings(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy & Security',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              _buildSwitchTile('Location Sharing', true),
              _buildSwitchTile('Profile Visibility', false),
              _buildSwitchTile('Data Analytics', true),
              _buildSwitchTile('Biometric Login', false),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // Location Settings
  void _showLocationSettings(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location Services',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              _buildSwitchTile('Always Allow', false),
              _buildSwitchTile('While Using App', true),
              _buildSwitchTile('Never', false),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // Language Settings
  void _showLanguageSettings(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Language & Region',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              _buildLanguageOption('English (US)', true),
              _buildLanguageOption('Spanish', false),
              _buildLanguageOption('French', false),
              _buildLanguageOption('German', false),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // Help Center
  void _showHelpCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help Center',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildFAQItem(
                        'How do I create a safety request?',
                        'Tap the "Create Request" button on the home screen, select your destination, and confirm your request. Our system will connect you with nearby safety partners.',
                      ),
                      _buildFAQItem(
                        'How do I update my emergency contacts?',
                        'Go to Account > Privacy & Security > Emergency Contacts. You can add, edit, or remove contacts from your safety network.',
                      ),
                      _buildFAQItem(
                        'What should I do if I feel unsafe?',
                        'Use the emergency button in the app to immediately share your location with trusted contacts and contact emergency services if needed.',
                      ),
                      _buildFAQItem(
                        'How do I report an incident?',
                        'Use the "Report Incident" feature in the app menu. Provide details about the incident and our support team will assist you.',
                      ),
                      _buildFAQItem(
                        'Can I use the app offline?',
                        'Basic safety features work offline, but for full functionality including real-time location sharing, an internet connection is required.',
                      ),
                      _buildFAQItem(
                        'How do I change my notification settings?',
                        'Go to Account > Notifications to customize which alerts you receive and how often.',
                      ),
                      _buildFAQItem(
                        'Is my location data secure?',
                        'Yes, we use end-to-end encryption and only share your location with your explicitly chosen contacts.',
                      ),
                      _buildFAQItem(
                        'How do I delete my account?',
                        'Contact our support team through the app. We\'ll guide you through the account deletion process.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Contact Support
  void _showContactSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contact Support',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildContactOption(
                        Icons.email,
                        'Email Support',
                        'support@womengo.com',
                        'Get help via email',
                      ),
                      _buildContactOption(
                        Icons.phone,
                        'Phone Support',
                        '+1 (555) 123-4567',
                        'Call us directly',
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          _startAdminChat();
                        },
                        child: _buildContactOption(
                          Icons.chat,
                          'Live Chat',
                          'Available 24/7',
                          'Chat with our team',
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
    );
  }

  Widget _buildSwitchTile(String title, bool initialValue) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              Switch(
                value: initialValue,
                onChanged: (value) {
                  setState(() {
                    initialValue = value;
                  });
                },
                activeColor: Colors.blue[300],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(String language, bool isSelected) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue[300]!.withOpacity(0.2) : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: Colors.blue[300]!, width: 1) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            language,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check,
              color: Colors.blue[300],
              size: 20,
            ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            answer,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
      iconColor: Colors.blue[300],
      collapsedIconColor: Colors.grey[600],
      backgroundColor: const Color(0xFF2A2A2A),
      collapsedBackgroundColor: const Color(0xFF2A2A2A),
    );
  }

  Widget _buildContactOption(IconData icon, String title, String subtitle, String description) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue[300]!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.blue[300], size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.blue[300],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: Colors.grey[600],
            size: 16,
          ),
        ],
      ),
    );
  }

  // Helper methods for edit profile form
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEditTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(color: Colors.white),
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(color: Colors.grey[400]),
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: Colors.blue[300]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildEditDropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(icon, color: Colors.blue[300]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dropdownColor: const Color(0xFF2A2A2A),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // Temporary method to setup admin access
  Future<void> _setupAdminAccess() async {
    if (user == null) return;

    try {
      // Update user document with admin privileges
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'isAdmin': true,
        'role': 'admin',
        'userType': 'Admin',
        'isVerified': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update local user data
      _userData = {
        ..._userData ?? {},
        'isAdmin': true,
        'role': 'admin',
        'userType': 'Admin',
        'isVerified': true,
      };

      // Refresh the UI
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Admin access granted successfully! You can now access the Admin Panel.'),
          backgroundColor: Colors.green[600],
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to grant admin access. Please try again.'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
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
} 