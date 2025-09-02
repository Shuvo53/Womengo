import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Simple Prediction model
class Prediction {
  final String? placeId;
  final String? description;
  final String? mainText;
  final String? secondaryText;

  Prediction({
    this.placeId,
    this.description,
    this.mainText,
    this.secondaryText,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      placeId: json['place_id'],
      description: json['description'],
      mainText: json['structured_formatting']?['main_text'],
      secondaryText: json['structured_formatting']?['secondary_text'],
    );
  }
}

class SearchPlaces extends StatelessWidget {
  final Function(Prediction) onPlaceSelected;

  const SearchPlaces({
    super.key,
    required this.onPlaceSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Navigate to the search screen instead of using overlay
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SearchPlacesScreen(),
          ),
        );

        if (result != null && result is Prediction) {
          onPlaceSelected(result);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: const [
            Icon(Icons.search, color: Colors.black54),
            SizedBox(width: 10),
            Text(
              "Search for a location...",
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// New screen for location selection that returns a result
class SearchPlacesScreen extends StatefulWidget {
  @override
  _SearchPlacesScreenState createState() => _SearchPlacesScreenState();
}

class _SearchPlacesScreenState extends State<SearchPlacesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Prediction> _predictions = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(
          'Select Location',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search for a location...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                suffixIcon: _isLoading
                    ? Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[600]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[600]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue[300]!),
                ),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          
          // Results list
          Expanded(
            child: _predictions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Colors.grey[400],
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Search for a location to set as your reference point',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _predictions.length,
                    itemBuilder: (context, index) {
                      final prediction = _predictions[index];
                      return ListTile(
                        leading: Icon(
                          Icons.location_on,
                          color: Colors.blue[300],
                        ),
                        title: Text(
                          prediction.description ?? '',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: prediction.secondaryText != null
                            ? Text(
                                prediction.secondaryText!,
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                              )
                            : null,
                        onTap: () => _selectPlace(prediction),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) async {
    if (query.length < 3) {
      setState(() {
        _predictions = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://maps.googleapis.com/maps/api/place/autocomplete/json?'
          'input=${Uri.encodeComponent(query)}'
          '&key=AIzaSyC8QbZZt7NftyzP7L77BVJQI6EFsbOxEPA'
          '&components=country:bd'
          '&language=en',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          setState(() {
            _predictions = (data['predictions'] as List)
                .map((prediction) => Prediction.fromJson(prediction))
                .toList();
          });
        }
      }
    } catch (e) {
      print('Error searching places: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectPlace(Prediction prediction) async {
    try {
      // Get place details to get coordinates
      final response = await http.get(
        Uri.parse(
          'https://maps.googleapis.com/maps/api/place/details/json?'
          'place_id=${prediction.placeId}'
          '&fields=geometry,name'
          '&key=AIzaSyC8QbZZt7NftyzP7L77BVJQI6EFsbOxEPA',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final result = data['result'];
          final geometry = result['geometry'];
          final location = geometry['location'];
          
          // Create a result map with location data
          final resultData = {
            'name': prediction.description ?? prediction.mainText ?? 'Unknown Location',
            'latitude': location['lat'],
            'longitude': location['lng'],
          };

          Navigator.pop(context, resultData);
        }
      }
    } catch (e) {
      print('Error getting place details: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting location details'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
