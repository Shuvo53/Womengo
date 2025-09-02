import 'package:location/location.dart';

class LocationService {
  final Location _location = Location();

  Future<LocationData> getCurrentLocation() async {
    try {
      return await _location.getLocation();
    } catch (e) {
      rethrow;  // For error handling at the widget level
    }
  }
}
