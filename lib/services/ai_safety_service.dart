import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:location/location.dart';

enum RiskLevel { low, medium, high, critical }
enum SuggestionType { route, timing, safety, community, emergency }

class SafetySuggestion {
  final String id;
  final String title;
  final String description;
  final SuggestionType type;
  final RiskLevel riskLevel;
  final String icon;
  final DateTime timestamp;
  final Map<String, dynamic>? actionData;

  SafetySuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.riskLevel,
    required this.icon,
    required this.timestamp,
    this.actionData,
  });
}

class LocationRisk {
  final double latitude;
  final double longitude;
  final RiskLevel riskLevel;
  final String reason;
  final List<String> suggestions;

  LocationRisk({
    required this.latitude,
    required this.longitude,
    required this.riskLevel,
    required this.reason,
    required this.suggestions,
  });
}

class AISafetyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Random _random = Random();

  // Dummy data for simulation
  final List<LocationRisk> _knownRiskyAreas = [
    LocationRisk(
      latitude: 23.8103,
      longitude: 90.4125,
      riskLevel: RiskLevel.high,
      reason: "High crime rate reported in this area",
      suggestions: ["Use alternative route", "Travel with companion", "Avoid after 8 PM"],
    ),
    LocationRisk(
      latitude: 23.7808,
      longitude: 90.4200,
      riskLevel: RiskLevel.medium,
      reason: "Poor lighting and low foot traffic",
      suggestions: ["Prefer main roads", "Use well-lit paths", "Share location"],
    ),
  ];

  final List<String> _safetyTips = [
    "Share your location when traveling to new areas",
    "Keep emergency contacts updated",
    "Trust your instincts - if something feels wrong, seek help",
    "Stay in well-lit, populated areas when possible",
    "Let someone know your planned route and expected arrival time",
    "Keep your phone charged and carry a portable charger",
    "Avoid wearing expensive jewelry in unfamiliar areas",
    "Use official transportation services when possible",
  ];

  /// Get personalized safety suggestions based on user patterns
  Future<List<SafetySuggestion>> getPersonalizedSuggestions() async {
    List<SafetySuggestion> suggestions = [];

    try {
      final user = _auth.currentUser;
      if (user == null) return suggestions;

      // Simulate analyzing user data
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};

      // Time-based suggestions
      final hour = DateTime.now().hour;
      if (hour >= 20 || hour <= 6) {
        suggestions.add(SafetySuggestion(
          id: 'night_safety_${DateTime.now().millisecondsSinceEpoch}',
          title: "Night Travel Alert",
          description: "It's late. Consider sharing your location with trusted contacts and using well-lit routes.",
          type: SuggestionType.timing,
          riskLevel: RiskLevel.medium,
          icon: "🌙",
          timestamp: DateTime.now(),
          actionData: {"action": "share_location"},
        ));
      }

      // Emergency contact check
      if (userData['emergencyContact'] == null || userData['emergencyContact'].toString().isEmpty) {
        suggestions.add(SafetySuggestion(
          id: 'emergency_contact_${DateTime.now().millisecondsSinceEpoch}',
          title: "Add Emergency Contact",
          description: "You haven't set up emergency contacts yet. This is crucial for your safety.",
          type: SuggestionType.emergency,
          riskLevel: RiskLevel.high,
          icon: "🚨",
          timestamp: DateTime.now(),
          actionData: {"action": "add_emergency_contact"},
        ));
      }

      // Random safety tip
      if (_random.nextBool()) {
        final tip = _safetyTips[_random.nextInt(_safetyTips.length)];
        suggestions.add(SafetySuggestion(
          id: 'tip_${DateTime.now().millisecondsSinceEpoch}',
          title: "Safety Tip",
          description: tip,
          type: SuggestionType.safety,
          riskLevel: RiskLevel.low,
          icon: "💡",
          timestamp: DateTime.now(),
        ));
      }

      // Community-based suggestion
      suggestions.add(SafetySuggestion(
        id: 'community_${DateTime.now().millisecondsSinceEpoch}',
        title: "Community Safety Update",
        description: "3 users reported feeling safe on Main Street route today. Consider using this path.",
        type: SuggestionType.community,
        riskLevel: RiskLevel.low,
        icon: "👥",
        timestamp: DateTime.now(),
        actionData: {"route": "main_street"},
      ));

    } catch (e) {
      print('Error getting personalized suggestions: $e');
    }

    return suggestions;
  }

  /// Assess risk level for a specific location
  Future<RiskLevel> assessLocationRisk(double latitude, double longitude) async {
    // Simulate AI risk assessment
    
    // Check against known risky areas
    for (final riskyArea in _knownRiskyAreas) {
      final distance = _calculateDistance(
        latitude, longitude, 
        riskyArea.latitude, riskyArea.longitude
      );
      
      if (distance < 0.5) { // Within 500 meters
        return riskyArea.riskLevel;
      }
    }

    // Simulate time-based risk assessment
    final hour = DateTime.now().hour;
    if (hour >= 22 || hour <= 5) {
      return RiskLevel.medium; // Higher risk during late night/early morning
    }

    // Random factor to simulate other variables
    final randomFactor = _random.nextDouble();
    if (randomFactor > 0.8) return RiskLevel.medium;
    if (randomFactor > 0.95) return RiskLevel.high;
    
    return RiskLevel.low;
  }

  /// Get route safety suggestions
  Future<List<SafetySuggestion>> getRouteSuggestions(
    double startLat, double startLng,
    double endLat, double endLng
  ) async {
    List<SafetySuggestion> suggestions = [];

    // Check if route passes through risky areas
    for (final riskyArea in _knownRiskyAreas) {
      final distanceFromStart = _calculateDistance(startLat, startLng, riskyArea.latitude, riskyArea.longitude);
      final distanceFromEnd = _calculateDistance(endLat, endLng, riskyArea.latitude, riskyArea.longitude);
      
      if (distanceFromStart < 1.0 || distanceFromEnd < 1.0) {
        suggestions.add(SafetySuggestion(
          id: 'route_risk_${DateTime.now().millisecondsSinceEpoch}',
          title: "Route Safety Alert",
          description: "Your route passes near an area with safety concerns. ${riskyArea.reason}",
          type: SuggestionType.route,
          riskLevel: riskyArea.riskLevel,
          icon: "⚠️",
          timestamp: DateTime.now(),
          actionData: {
            "suggestions": riskyArea.suggestions,
            "alternative_route": true,
          },
        ));
      }
    }

    // Distance-based suggestions
    final routeDistance = _calculateDistance(startLat, startLng, endLat, endLng);
    if (routeDistance > 5.0) { // More than 5km
      suggestions.add(SafetySuggestion(
        id: 'long_route_${DateTime.now().millisecondsSinceEpoch}',
        title: "Long Journey Detected",
        description: "This is a long journey (${routeDistance.toStringAsFixed(1)}km). Consider sharing your location and checking in periodically.",
        type: SuggestionType.route,
        riskLevel: RiskLevel.medium,
        icon: "🛣️",
        timestamp: DateTime.now(),
        actionData: {"action": "share_location", "check_in": true},
      ));
    }

    return suggestions;
  }

  /// Get safety score for current location/time
  Future<int> getCurrentSafetyScore() async {
    try {
      Location location = Location();
      LocationData locationData = await location.getLocation();
      
      final riskLevel = await assessLocationRisk(
        locationData.latitude!,
        locationData.longitude!
      );

      // Convert risk level to score (0-100, higher is safer)
      switch (riskLevel) {
        case RiskLevel.low:
          return 85 + _random.nextInt(15); // 85-100
        case RiskLevel.medium:
          return 60 + _random.nextInt(25); // 60-85
        case RiskLevel.high:
          return 30 + _random.nextInt(30); // 30-60
        case RiskLevel.critical:
          return _random.nextInt(30); // 0-30
      }
    } catch (e) {
      print('Error calculating safety score: $e');
      return 75; // Default safe score
    }
  }

  /// Get contextual alerts based on current situation
  Future<List<SafetySuggestion>> getContextualAlerts() async {
    List<SafetySuggestion> alerts = [];

    try {
      // Weather-based alert (simulated)
      if (_random.nextDouble() > 0.7) {
        alerts.add(SafetySuggestion(
          id: 'weather_${DateTime.now().millisecondsSinceEpoch}',
          title: "Weather Alert",
          description: "Rain expected in your area. Visibility may be reduced. Extra caution recommended.",
          type: SuggestionType.safety,
          riskLevel: RiskLevel.medium,
          icon: "🌧️",
          timestamp: DateTime.now(),
        ));
      }

      // Event-based alert (simulated)
      if (_random.nextDouble() > 0.8) {
        alerts.add(SafetySuggestion(
          id: 'event_${DateTime.now().millisecondsSinceEpoch}',
          title: "Local Event Alert",
          description: "Large gathering detected nearby. Expect crowds and consider alternative routes.",
          type: SuggestionType.route,
          riskLevel: RiskLevel.low,
          icon: "🎉",
          timestamp: DateTime.now(),
        ));
      }

    } catch (e) {
      print('Error getting contextual alerts: $e');
    }

    return alerts;
  }

  /// Calculate distance between two points (simplified)
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // km
    
    double dLat = _toRadians(lat2 - lat1);
    double dLng = _toRadians(lng2 - lng1);
    
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLng / 2) * sin(dLng / 2);
    
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * (pi / 180);
  }

  /// Simulate learning from user feedback
  Future<void> provideFeedback(String suggestionId, bool helpful) async {
    // In a real implementation, this would update the AI model
    print('Feedback received for $suggestionId: ${helpful ? "helpful" : "not helpful"}');
    
    // Store feedback for future improvements
    try {
      await _firestore.collection('ai_feedback').add({
        'suggestionId': suggestionId,
        'helpful': helpful,
        'userId': _auth.currentUser?.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error storing feedback: $e');
    }
  }

  /// Get emergency prediction (simplified simulation)
  Future<bool> detectPotentialEmergency() async {
    // This would analyze patterns like:
    // - Unusual movement patterns
    // - Extended time in one location
    // - Deviation from planned route
    
    // For now, randomly simulate detection (very low probability)
    return _random.nextDouble() > 0.98;
  }
}
