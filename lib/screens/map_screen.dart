import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../services/location_service.dart';
// import '../widgets/destination_dialog.dart';
// import '../widgets/time_dialog.dart';
import 'package:location/location.dart' as device_location;
// import 'package:location/location.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import '../screens/requests_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late GoogleMapController _controller;
  final device_location.Location _location = device_location.Location();
  LatLng? _startLocation;
  LatLng? _destinationLocation;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _apiKey = "AIzaSyC8QbZZt7NftyzP7L77BVJQI6EFsbOxEPA";
  TextEditingController _fromController = TextEditingController();
  TextEditingController _toController = TextEditingController();
  DateTime? _startTime;
  DateTime? _endTime;
  final _auth = FirebaseAuth.instance;
  bool _selectingFrom = true;
  bool _isLoading = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _initializeLocation();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    bool _serviceEnabled;
    device_location.PermissionStatus _permissionGranted;

    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _location.requestService();
      if (!_serviceEnabled) return;
    }

    _permissionGranted = await _location.hasPermission();
    if (_permissionGranted == device_location.PermissionStatus.denied) {
      _permissionGranted = await _location.requestPermission();
      if (_permissionGranted != device_location.PermissionStatus.granted) return;
    }

    final locationData = await _location.getLocation();
    if (mounted) {
      setState(() {
        _startLocation = LatLng(locationData.latitude!, locationData.longitude!);
      });
      // Only animate camera if controller is available
      if (_controller != null) {
        _controller.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(locationData.latitude!, locationData.longitude!),
            zoom: 15,
          ),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Column(
        children: [
          // Map - Takes 75% of screen
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(23.777176, 90.399452),
                    zoom: 14,
                  ),
                  mapType: MapType.normal,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onMapCreated: (controller) {
                    _controller = controller;
                    // If we already have a start location, animate to it
                    if (_startLocation != null) {
                      _controller.animateCamera(CameraUpdate.newCameraPosition(
                        CameraPosition(
                          target: _startLocation!,
                          zoom: 15,
                        ),
                      ));
                    }
                  },
                  onTap: _handleMapTap,
                  markers: {
                    if (_startLocation != null)
                      Marker(
                        markerId: MarkerId('start'),
                        position: _startLocation!,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                        infoWindow: InfoWindow(title: 'Starting Point'),
                      ),
                    if (_destinationLocation != null)
                      Marker(
                        markerId: MarkerId('dest'),
                        position: _destinationLocation!,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                        infoWindow: InfoWindow(title: 'Destination'),
                      ),
                  },
                ),

                // Top App Bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 16,
                      left: 16,
                      right: 16,
                      bottom: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Create Walking Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _getCurrentLocation,
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Icon(
                              Icons.my_location,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Section - Takes 25% of screen
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Row(
              children: [
                // Route Details Box - Takes 70% of bottom section
                Expanded(
                  flex: 7,
                  child: Container(
                    margin: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            children: [
                              Icon(
                                Icons.route,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Route Details',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),

                          // From Location
                          _buildLocationField(
                            controller: _fromController,
                            hint: 'Select starting point',
                            icon: Icons.trip_origin,
                            color: Colors.blue[300]!,
                            isSelected: _selectingFrom,
                            onTap: () {
                              setState(() {
                                _selectingFrom = true;
                              });
                              _showSelectionHint('Tap on map to select starting point', Colors.blue[300]!);
                            },
                          ),
                          
                          SizedBox(height: 10),

                          // To Location
                          _buildLocationField(
                            controller: _toController,
                            hint: 'Select destination',
                            icon: Icons.place,
                            color: Colors.red[300]!,
                            isSelected: !_selectingFrom,
                            onTap: () {
                              setState(() {
                                _selectingFrom = false;
                              });
                              _showSelectionHint('Tap on map to select destination', Colors.red[300]!);
                            },
                          ),

                          // Time Selection
                          if (_startTime != null || _endTime != null)
                            Container(
                              margin: EdgeInsets.only(top: 10),
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${_formatTime(_startTime)} - ${_formatTime(_endTime)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _selectTimeRange,
                                    child: Container(
                                      padding: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                                      ),
                                      child: Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Action Buttons
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: _selectTimeRange,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Set Time',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _clearAll,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.red.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.clear,
                                          color: Colors.red[300],
                                          size: 16,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Clear',
                                          style: TextStyle(
                                            color: Colors.red[300],
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),

                // Submit Button - Takes 30% of bottom section
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: EdgeInsets.fromLTRB(0, 16, 16, 16),
                    child: GestureDetector(
                      onTap: _isLoading ? null : _submitRequest,
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isLoading)
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            else
                              Icon(
                                Icons.send,
                                color: Colors.white,
                                size: 32,
                              ),
                            SizedBox(height: 8),
                            Text(
                              _isLoading ? 'Submitting...' : 'Submit\nRequest',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.white.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 16,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.text.isEmpty ? hint : controller.text,
                  style: TextStyle(
                    color: controller.text.isEmpty ? Colors.grey[400] : Colors.white,
                    fontSize: 14,
                    fontWeight: controller.text.isEmpty ? FontWeight.normal : FontWeight.w500,
                  ),
                ),
              ),
              if (controller.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      controller.clear();
                      if (controller == _fromController) {
                        _startLocation = null;
                      } else {
                        _destinationLocation = null;
                      }
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.clear,
                      color: Colors.grey[400],
                      size: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSelectionHint(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2A2A2A),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _fromController.clear();
      _toController.clear();
      _startLocation = null;
      _destinationLocation = null;
      _startTime = null;
      _endTime = null;
    });
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _handleMapTap(LatLng location) async {
    String address = await _reverseGeocode(location);
    
    setState(() {
      if (_selectingFrom) {
        _startLocation = location;
        _fromController.text = address;
        // After selecting start location, automatically switch to destination selection
        _selectingFrom = false;
        _showSelectionHint('Now tap to select your destination', Colors.red[300]!);
      } else {
        _destinationLocation = location;
        _toController.text = address;
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          _showSelectionHint('Location service is disabled', Colors.red[300]!);
          return;
        }
      }

      // Check location permission
      device_location.PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == device_location.PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != device_location.PermissionStatus.granted) {
          _showSelectionHint('Location permission denied', Colors.red[300]!);
          return;
        }
      }

      // Get current location
      final locationData = await _location.getLocation();
      
      if (locationData.latitude == null || locationData.longitude == null) {
        _showSelectionHint('Unable to get current location', Colors.red[300]!);
        return;
      }

      final position = LatLng(locationData.latitude!, locationData.longitude!);
      
      // Animate camera to current location
      if (_controller != null) {
        _controller.animateCamera(CameraUpdate.newLatLngZoom(position, 15));
      }
      
      // Get address for current location
      final address = await _reverseGeocode(position);
      
      setState(() {
        _startLocation = position;
        _fromController.text = address;
        _selectingFrom = false; // Switch to destination selection
      });
      
      _showSelectionHint('Current location set! Now tap to select destination', Colors.green[300]!);
      
    } catch (e) {
      print("Error getting current location: $e");
      _showSelectionHint('Error getting current location: $e', Colors.red[300]!);
    }
  }

  Future<String> _reverseGeocode(LatLng location) async {
    final String url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=${location.latitude},${location.longitude}&key=$_apiKey";

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        final result = data['results'].first;
        
        // Try to get a more user-friendly address
        if (result['address_components'] != null && result['address_components'].isNotEmpty) {
          final List<dynamic> components = result['address_components'];
          final List<String> relevantComponents = [];

          for (var component in components) {
            if (component['types'] != null) {
              if (!component['types'].contains('postal_code') &&
                  !component['types'].contains('plus_code') &&
                  !component['types'].contains('administrative_area_level_2')) {
                relevantComponents.add(component['long_name']);
              }
            }
          }

          if (relevantComponents.isNotEmpty) {
            return relevantComponents.take(2).join(', ');
          }
        }
        
        // Fallback to formatted address if components aren't helpful
        if (result['formatted_address'] != null) {
          return result['formatted_address']!
              .split(',')
              .take(2)
              .join(',')
              .replaceAll(RegExp(r'\d{5,}'), '')
              .trim();
        }
      }
      return 'Unknown Location';
    } catch (e) {
      print("Error in reverse geocoding: $e");
      return 'Unknown Location';
    }
  }

  Future<void> _selectTimeRange() async {
    final now = TimeOfDay.now();
    
    final TimeOfDay? startTime = await showTimePicker(
      context: context,
      initialTime: now,
      helpText: 'Select Start Time',
    );
    
    if (startTime != null) {
      // Show end time picker
      final TimeOfDay? endTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: startTime.hour + 1,
          minute: startTime.minute,
        ),
        helpText: 'Select End Time',
      );
      
      if (endTime != null) {
        // Validate that end time is after start time
        final startDateTime = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          startTime.hour,
          startTime.minute,
        );
        
        final endDateTime = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          endTime.hour,
          endTime.minute,
        );
        
        if (endDateTime.isBefore(startDateTime)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('End time must be after start time')),
          );
          return;
        }
        
        setState(() {
          _startTime = startDateTime;
          _endTime = endDateTime;
        });
      }
    }
  }

  Future<void> _submitRequest() async {
    if (_startLocation == null || _destinationLocation == null || 
        _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _firestore.collection('walking_requests').add({
        'userId': _auth.currentUser?.uid,
        'userEmail': _auth.currentUser?.email,
        'from': _fromController.text,
        'to': _toController.text,
        'fromLocation': GeoPoint(_startLocation!.latitude, _startLocation!.longitude),
        'toLocation': GeoPoint(_destinationLocation!.latitude, _destinationLocation!.longitude),
        'startTime': _startTime!.toIso8601String(),
        'endTime': _endTime!.toIso8601String(),
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request submitted successfully!')),
      );

      // Reset form
      setState(() {
        _fromController.clear();
        _toController.clear();
        _startLocation = null;
        _destinationLocation = null;
        _startTime = null;
        _endTime = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting request: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
