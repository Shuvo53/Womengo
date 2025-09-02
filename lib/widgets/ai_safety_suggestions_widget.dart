import 'package:flutter/material.dart';
import '../services/ai_safety_service.dart';

class AISafetySuggestionsWidget extends StatefulWidget {
  @override
  _AISafetySuggestionsWidgetState createState() => _AISafetySuggestionsWidgetState();
}

class _AISafetySuggestionsWidgetState extends State<AISafetySuggestionsWidget> {
  final AISafetyService _aiService = AISafetyService();
  List<SafetySuggestion> _suggestions = [];
  bool _isLoading = true;
  int _safetyScore = 0;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    setState(() => _isLoading = true);
    
    try {
      final suggestions = await _aiService.getPersonalizedSuggestions();
      final contextualAlerts = await _aiService.getContextualAlerts();
      final safetyScore = await _aiService.getCurrentSafetyScore();
      
      setState(() {
        _suggestions = [...suggestions, ...contextualAlerts];
        _safetyScore = safetyScore;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading AI suggestions: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Safety Score Card
          _buildSafetyScoreCard(),
          
          SizedBox(height: 16),
          
          // AI Suggestions Header
          Row(
            children: [
              Icon(Icons.psychology, color: Colors.blue[300], size: 24),
              SizedBox(width: 8),
              Text(
                'AI Safety Suggestions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.grey[400]),
                onPressed: _loadSuggestions,
              ),
            ],
          ),
          
          SizedBox(height: 12),
          
          // Suggestions List
          if (_isLoading)
            _buildLoadingWidget()
          else if (_suggestions.isEmpty)
            _buildEmptyWidget()
          else
            _buildSuggestionsList(),
        ],
      ),
    );
  }

  Widget _buildSafetyScoreCard() {
    Color scoreColor;
    String scoreText;
    IconData scoreIcon;
    
    if (_safetyScore >= 80) {
      scoreColor = Colors.green;
      scoreText = "Excellent";
      scoreIcon = Icons.shield;
    } else if (_safetyScore >= 60) {
      scoreColor = Colors.orange;
      scoreText = "Good";
      scoreIcon = Icons.warning_amber;
    } else {
      scoreColor = Colors.red;
      scoreText = "Caution";
      scoreIcon = Icons.error;
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scoreColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(scoreIcon, color: scoreColor, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Safety Score',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '$_safetyScore/100',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      scoreText,
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Score progress indicator
          Container(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              value: _safetyScore / 100,
              backgroundColor: Colors.grey[700],
              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
              strokeWidth: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      height: 100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.blue[300]),
            SizedBox(height: 8),
            Text(
              'Analyzing safety patterns...',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.check_circle, color: Colors.green[300], size: 48),
          SizedBox(height: 12),
          Text(
            'All Good!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'No immediate safety concerns detected. Stay safe!',
            style: TextStyle(color: Colors.grey[400]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return Column(
      children: _suggestions.map((suggestion) => _buildSuggestionCard(suggestion)).toList(),
    );
  }

  Widget _buildSuggestionCard(SafetySuggestion suggestion) {
    Color riskColor = _getRiskColor(suggestion.riskLevel);
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: riskColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  suggestion.icon,
                  style: TextStyle(fontSize: 16),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _getRiskLevelText(suggestion.riskLevel),
                      style: TextStyle(
                        color: riskColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildRiskIndicator(suggestion.riskLevel),
            ],
          ),
          
          SizedBox(height: 12),
          
          Text(
            suggestion.description,
            style: TextStyle(
              color: Colors.grey[300],
              fontSize: 14,
              height: 1.4,
            ),
          ),
          
          if (suggestion.actionData != null) ...[
            SizedBox(height: 12),
            _buildActionButtons(suggestion),
          ],
          
          SizedBox(height: 12),
          
          // Feedback buttons
          Row(
            children: [
              Spacer(),
              TextButton.icon(
                onPressed: () => _provideFeedback(suggestion.id, true),
                icon: Icon(Icons.thumb_up, size: 16, color: Colors.green[400]),
                label: Text(
                  'Helpful',
                  style: TextStyle(color: Colors.green[400], fontSize: 12),
                ),
              ),
              SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _provideFeedback(suggestion.id, false),
                icon: Icon(Icons.thumb_down, size: 16, color: Colors.red[400]),
                label: Text(
                  'Not helpful',
                  style: TextStyle(color: Colors.red[400], fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(SafetySuggestion suggestion) {
    final actionData = suggestion.actionData!;
    List<Widget> buttons = [];

    if (actionData['action'] == 'share_location') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () => _handleAction('share_location'),
          icon: Icon(Icons.location_on, size: 16),
          label: Text('Share Location'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      );
    }

    if (actionData['action'] == 'add_emergency_contact') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () => _handleAction('add_emergency_contact'),
          icon: Icon(Icons.contact_phone, size: 16),
          label: Text('Add Contact'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[600],
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      );
    }

    if (actionData['alternative_route'] == true) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () => _handleAction('alternative_route'),
          icon: Icon(Icons.alt_route, size: 16),
          label: Text('See Alternatives'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[600],
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: buttons,
    );
  }

  Widget _buildRiskIndicator(RiskLevel riskLevel) {
    Color color = _getRiskColor(riskLevel);
    int dots = riskLevel.index + 1;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        return Container(
          margin: EdgeInsets.only(left: 2),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: index < dots ? color : Colors.grey[600],
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Color _getRiskColor(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.low:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.critical:
        return Colors.red[900]!;
    }
  }

  String _getRiskLevelText(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.low:
        return 'LOW PRIORITY';
      case RiskLevel.medium:
        return 'MEDIUM PRIORITY';
      case RiskLevel.high:
        return 'HIGH PRIORITY';
      case RiskLevel.critical:
        return 'CRITICAL';
    }
  }

  void _handleAction(String action) {
    switch (action) {
      case 'share_location':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location sharing activated'),
            backgroundColor: Colors.blue[600],
          ),
        );
        break;
      case 'add_emergency_contact':
        Navigator.pushNamed(context, '/settings');
        break;
      case 'alternative_route':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening route alternatives...'),
            backgroundColor: Colors.orange[600],
          ),
        );
        break;
    }
  }

  void _provideFeedback(String suggestionId, bool helpful) {
    _aiService.provideFeedback(suggestionId, helpful);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(helpful ? 'Thank you for your feedback!' : 'Feedback noted. We\'ll improve our suggestions.'),
        backgroundColor: helpful ? Colors.green[600] : Colors.orange[600],
        duration: Duration(seconds: 2),
      ),
    );
  }
}
