import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'account_screen.dart';
import '../drawer/activity_page.dart';
import 'emergency_location_screen.dart';
import 'emergency_call_screen.dart';
import 'safety_network_screen.dart';
import 'service_placeholder_screen.dart';
import 'chat_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _initializeScreens();
  }

  void _initializeScreens() {
    _screens = [
      HomeScreen(),
      ServicesScreen(key: ValueKey('services'), onBackToHome: _navigateToHome),
      ChatListScreen(key: ValueKey('chat'), onBackToHome: _navigateToHome),
      ActivityPage(key: ValueKey('activity'), onBackToHome: _navigateToHome),
      AccountScreen(key: ValueKey('account'), onBackToHome: _navigateToHome),
    ];
  }

  void _navigateToHome() {
    setState(() {
      _selectedIndex = 0;
    });
  }

  void _navigateWithAnimation(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  // Custom page transition animation
  Widget _buildPageTransition(Widget child) {
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
      child: child,
    );
  }

  // Get screen title based on index
  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Home';
      case 1:
        return 'Services';
      case 2:
        return 'Chat';
      case 3:
        return 'Activity';
      case 4:
        return 'Account';
      default:
        return 'Womengo';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvoked: (didPop) {
        if (!didPop && _selectedIndex != 0) {
          _navigateToHome();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: AnimatedSwitcher(
          duration: Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              )),
              child: child,
            );
          },
          child: _screens[_selectedIndex],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            border: Border(
              top: BorderSide(color: Colors.grey[800]!, width: 0.5),
            ),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey[600],
            elevation: 0,
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (index != _selectedIndex) {
                _navigateWithAnimation(index);
              }
            },
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: 'Services',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat),
                label: 'Chat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'Activity',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Services Screen
class ServicesScreen extends StatelessWidget {
  final VoidCallback onBackToHome;

  const ServicesScreen({Key? key, required this.onBackToHome}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: onBackToHome,
        ),
        title: Text(
          'Services',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Safety Services Section
            Text(
              'Safety Services',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildServiceCard(
              icon: Icons.location_on,
              title: 'Emergency Location',
              description: 'Share your location with trusted contacts',
              color: Colors.red[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmergencyLocationScreen(),
                  ),
                );
              },
            ),
            
            _buildServiceCard(
              icon: Icons.phone,
              title: 'Emergency Call',
              description: 'Quick access to emergency services',
              color: Colors.orange[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmergencyCallScreen(),
                  ),
                );
              },
            ),
            
            _buildServiceCard(
              icon: Icons.group,
              title: 'Safety Network',
              description: 'Connect with your safety contacts',
              color: Colors.blue[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SafetyNetworkScreen(),
                  ),
                );
              },
            ),
            
            SizedBox(height: 32),
            
            // Transportation Services Section
            Text(
              'Transportation Services',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildServiceCard(
              icon: Icons.directions_car,
              title: 'Safe Ride',
              description: 'Book verified drivers for safe transportation',
              color: Colors.green[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServicePlaceholderScreen(
                      title: 'Safe Ride',
                      description: 'Book verified drivers for safe transportation',
                      icon: Icons.directions_car,
                      color: Colors.green[300]!,
                    ),
                  ),
                );
              },
            ),
            
            _buildServiceCard(
              icon: Icons.directions_walk,
              title: 'Walking Companion',
              description: 'Find walking companions for your route',
              color: Colors.purple[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServicePlaceholderScreen(
                      title: 'Walking Companion',
                      description: 'Find walking companions for your route',
                      icon: Icons.directions_walk,
                      color: Colors.purple[300]!,
                    ),
                  ),
                );
              },
            ),
            
            _buildServiceCard(
              icon: Icons.directions_bus,
              title: 'Public Transport',
              description: 'Real-time public transport information',
              color: Colors.teal[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServicePlaceholderScreen(
                      title: 'Public Transport',
                      description: 'Real-time public transport information',
                      icon: Icons.directions_bus,
                      color: Colors.teal[300]!,
                    ),
                  ),
                );
              },
            ),
            
            SizedBox(height: 32),
            
            // Community Services Section
            Text(
              'Community Services',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            
            _buildServiceCard(
              icon: Icons.event,
              title: 'Safety Events',
              description: 'Join safety awareness events and workshops',
              color: Colors.pink[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServicePlaceholderScreen(
                      title: 'Safety Events',
                      description: 'Join safety awareness events and workshops',
                      icon: Icons.event,
                      color: Colors.pink[300]!,
                    ),
                  ),
                );
              },
            ),
            
            _buildServiceCard(
              icon: Icons.forum,
              title: 'Community Forum',
              description: 'Connect with the Womengo community',
              color: Colors.indigo[300]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServicePlaceholderScreen(
                      title: 'Community Forum',
                      description: 'Connect with the Womengo community',
                      icon: Icons.forum,
                      color: Colors.indigo[300]!,
                    ),
                  ),
                );
              },
            ),
            
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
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
          description,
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
} 