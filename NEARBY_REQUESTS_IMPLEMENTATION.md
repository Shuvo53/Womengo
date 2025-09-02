# Nearby Requests Implementation

## Overview
The nearby requests functionality has been implemented in the `ViewRequestsMapScreen` to show walking requests within 1km of a configurable location.

## Key Features

### 1. Default Location
- **Default Location**: KUET, Fulbarigate, Khulna (22.8167, 89.5500)
- The app starts with this location as the reference point for nearby requests

### 2. Configurable Location
- **Location Picker**: Users can set a custom location using the location picker button (📍 icon)
- **Reset Button**: Users can reset to the default location using the home button (🏠 icon)
- **Location Display**: Current location name is shown in the header

### 3. Map Controls
The map includes several control buttons:
- **📍 Location Picker**: Opens location search screen to set custom location
- **🏠 Reset Location**: Resets to default KUET location
- **📍 Show All Markers**: Shows all nearby request markers on the map
- **🔄 Refresh**: Reloads nearby requests

### 4. Distance Calculation
- Uses Haversine formula to calculate distance between two points
- Shows requests within 1km of the selected location
- Distance is calculated from the reference point to each request's starting location

### 5. Visual Indicators
- **Blue Marker**: Current reference location
- **Orange Markers**: Starting points of nearby requests
- **Green Markers**: Destinations of nearby requests
- **Request Count**: Shows number of nearby requests in header

## Technical Implementation

### Files Modified
1. `lib/screens/view_requests_map_screen.dart` - Main implementation
2. `lib/screens/search_places.dart` - Enhanced with SearchPlacesScreen

### Key Methods
- `_loadNearbyRequests()` - Loads and filters requests within 1km
- `_calculateDistance()` - Calculates distance using Haversine formula
- `_setCustomLocation()` - Opens location picker
- `_resetToDefaultLocation()` - Resets to default location
- `_addCurrentLocationMarker()` - Adds current location marker to map

### Data Flow
1. App initializes with default KUET location
2. Loads all pending requests from Firestore
3. Filters requests within 1km of current location
4. Displays filtered requests in the list
5. Shows markers on the map for visual reference

## Usage Instructions

1. **View Nearby Requests**: Open the view requests screen to see requests within 1km of KUET
2. **Change Location**: Tap the location picker button (📍) to search and select a new location
3. **Reset Location**: Tap the home button (🏠) to return to KUET location
4. **View on Map**: Tap "Show All Markers" to see all nearby requests on the map
5. **Refresh**: Tap the refresh button to reload requests

## API Requirements
- Google Places API for location search
- Google Maps API for map display
- Firebase Firestore for request data

## Future Enhancements
- Add distance display for each request
- Implement location-based notifications
- Add radius visualization on map
- Support for different distance ranges
