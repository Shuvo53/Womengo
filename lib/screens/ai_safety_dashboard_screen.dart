import 'package:flutter/material.dart';
import '../services/ai_safety_service.dart';
import '../widgets/ai_safety_suggestions_widget.dart';

class AISafetyDashboardScreen extends StatefulWidget {
  @override
  _AISafetyDashboardScreenState createState() => _AISafetyDashboardScreenState();
}

class _AISafetyDashboardScreenState extends State<AISafetyDashboardScreen>
    with SingleTickerProviderStateMixin {
  final AISafetyService _aiService = AISafetyService();
  late TabController _tabController;
  
  List<SafetySuggestion> _allSuggestions = [];
  List<SafetySuggestion> _routeSuggestions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final suggestions = await _aiService.getPersonalizedSuggestions();
      final contextualAlerts = await _aiService.getContextualAlerts();
      
      // Simulate route suggestions (you can replace with actual route data)
      final routeSuggestions = await _aiService.getRouteSuggestions(
        23.8103, 90.4125, // Example coordinates
        23.7808, 90.4200,
      );
      
      setState(() {
        _allSuggestions = [...suggestions, ...contextualAlerts];
        _routeSuggestions = routeSuggestions;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading AI dashboard data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1a1a1a),
      appBar: AppBar(
        backgroundColor: Color(0xFF1a1a1a),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.psychology, color: Colors.blue[300]),
            SizedBox(width: 8),
            Text(
              'AI Safety Assistant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.grey[400]),
            onPressed: _loadData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue[300],
          labelColor: Colors.blue[300],
          unselectedLabelColor: Colors.grey[400],
          tabs: [
            Tab(
              icon: Icon(Icons.dashboard),
              text: 'Overview',
            ),
            Tab(
              icon: Icon(Icons.route),
              text: 'Routes',
            ),
            Tab(
              icon: Icon(Icons.analytics),
              text: 'Insights',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildRoutesTab(),
          _buildInsightsTab(),
        ],
      ),
    );
  }
//   How it works:
// Location Check: Compares current location against a database of known risky areas
// Distance Calculation: Uses GPS coordinates to calculate proximity to risky areas
// Time Factor: Automatically increases risk level during night hours (10 PM - 5 AM)
// Default Safe: Returns low risk if no concerns detected

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // AI Suggestions Widget
          AISafetySuggestionsWidget(),
          
          // Quick Actions
          _buildQuickActions(),
          
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildRoutesTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Route Safety Analysis',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          if (_isLoading)
            Center(child: CircularProgressIndicator(color: Colors.blue[300]))
          else if (_routeSuggestions.isEmpty)
            _buildEmptyRouteWidget()
          else
            ..._routeSuggestions.map((suggestion) => _buildRouteSuggestionCard(suggestion)),
          
          SizedBox(height: 24),
          
          // Route Planning Tool
          _buildRoutePlanningTool(),
        ],
      ),
    );
  }

  Widget _buildInsightsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Safety Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          // Safety Trends
          _buildSafetyTrends(),
          
          SizedBox(height: 20),
          
          // Personal Safety Stats
          _buildPersonalStats(),
          
          SizedBox(height: 20),
          
          // Community Insights
          _buildCommunityInsights(),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Safety Actions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.location_on,
                  title: 'Check Area Safety',
                  color: Colors.blue,
                  onTap: () => _checkAreaSafety(),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.route,
                  title: 'Analyze Route',
                  color: Colors.green,
                  onTap: () => _analyzeRoute(),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.emergency,
                  title: 'Emergency Check',
                  color: Colors.red,
                  onTap: () => _emergencyCheck(),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.tips_and_updates,
                  title: 'Safety Tips',
                  color: Colors.orange,
                  onTap: () => _showSafetyTips(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRouteWidget() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.route, color: Colors.blue[300], size: 48),
          SizedBox(height: 12),
          Text(
            'No Route Analysis Available',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Plan a route to get safety recommendations',
            style: TextStyle(color: Colors.grey[400]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSuggestionCard(SafetySuggestion suggestion) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.route, color: Colors.orange, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            suggestion.description,
            style: TextStyle(
              color: Colors.grey[300],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutePlanningTool() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Route Planning Tool',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          TextField(
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter destination',
              hintStyle: TextStyle(color: Colors.grey[500]),
              filled: true,
              fillColor: Color(0xFF1a1a1a),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.location_on, color: Colors.grey[400]),
            ),
          ),
          
          SizedBox(height: 12),
          
          ElevatedButton.icon(
            onPressed: () => _analyzeRoute(),
            icon: Icon(Icons.analytics),
            label: Text('Analyze Route Safety'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTrends() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Safety Trends (Last 7 Days)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          // Simulated trend data
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTrendItem('Average Score', '82', Colors.green, Icons.trending_up),
              _buildTrendItem('Alerts', '3', Colors.orange, Icons.warning),
              _buildTrendItem('Safe Routes', '15', Colors.blue, Icons.route),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalStats() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Safety Profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          _buildStatRow('Emergency Contacts', '2', Icons.contact_phone),
          _buildStatRow('Safe Locations', '5', Icons.location_on),
          _buildStatRow('Routes Analyzed', '12', Icons.route),
          _buildStatRow('Safety Score Avg', '85', Icons.shield),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[300], size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[300]),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityInsights() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Community Safety Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          
          _buildCommunityItem(
            'Most Popular Safe Route',
            'Main Street → University',
            Icons.trending_up,
            Colors.green,
          ),
          _buildCommunityItem(
            'Recently Reported Area',
            'Old Town District',
            Icons.warning,
            Colors.orange,
          ),
          _buildCommunityItem(
            'Safest Time to Travel',
            '10 AM - 6 PM',
            Icons.access_time,
            Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityItem(String title, String subtitle, IconData icon, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _checkAreaSafety() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2A2A2A),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.blue[300]),
            SizedBox(height: 16),
            Text(
              'Analyzing current area safety...',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );

    // Simulate analysis
    await Future.delayed(Duration(seconds: 2));
    Navigator.pop(context);

    final safetyScore = await _aiService.getCurrentSafetyScore();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2A2A2A),
        title: Text(
          'Area Safety Analysis',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              safetyScore >= 80 ? Icons.shield : Icons.warning,
              color: safetyScore >= 80 ? Colors.green : Colors.orange,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'Safety Score: $safetyScore/100',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              safetyScore >= 80 
                ? 'This area is generally safe'
                : 'Exercise caution in this area',
              style: TextStyle(color: Colors.grey[300]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }

  void _analyzeRoute() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Route analysis feature coming soon!'),
        backgroundColor: Colors.blue[600],
      ),
    );
  }

  void _emergencyCheck() async {
    final emergencyDetected = await _aiService.detectPotentialEmergency();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2A2A2A),
        title: Text(
          'Emergency Detection',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              emergencyDetected ? Icons.error : Icons.check_circle,
              color: emergencyDetected ? Colors.red : Colors.green,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              emergencyDetected 
                ? 'Potential emergency patterns detected'
                : 'No emergency patterns detected',
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }

  void _showSafetyTips() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2A2A2A),
        title: Text(
          'AI Safety Tips',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '💡 Always trust your instincts',
              style: TextStyle(color: Colors.grey[300]),
            ),
            SizedBox(height: 8),
            Text(
              '📱 Keep your phone charged',
              style: TextStyle(color: Colors.grey[300]),
            ),
            SizedBox(height: 8),
            Text(
              '👥 Stay in populated areas',
              style: TextStyle(color: Colors.grey[300]),
            ),
            SizedBox(height: 8),
            Text(
              '🌟 Share your location with trusted contacts',
              style: TextStyle(color: Colors.grey[300]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it', style: TextStyle(color: Colors.blue[300])),
          ),
        ],
      ),
    );
  }
}
