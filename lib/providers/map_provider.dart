import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

/// Provider for managing OpenStreetMap state and location services
class MapProvider with ChangeNotifier {
  MapController? _mapController;
  LatLng _initialPosition = const LatLng(37.7749, -122.4194); // San Francisco default
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;

  // Getters
  MapController? get mapController => _mapController;
  LatLng get initialPosition => _initialPosition;
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize map and get current location
  Future<void> initializeMap() async {
    _setLoading(true);
    try {
      await _getCurrentLocation();
      _setError(null);
    } catch (e) {
      _setError('Failed to initialize map: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Set map controller
  void setMapController(MapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  /// Get current user location
  Future<void> _getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _currentPosition = position;
      _initialPosition = LatLng(position.latitude, position.longitude);
      
      // Move map to current location
      if (_mapController != null) {
        _mapController!.move(_initialPosition, 14.0);
      }
      
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to get location: $e');
    }
  }

  /// Go to current location
  Future<void> goToCurrentLocation() async {
    _setLoading(true);
    try {
      await _getCurrentLocation();
    } catch (e) {
      _setError('Failed to get current location: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Move map to specific location
  void moveToLocation(LatLng location, {double? zoom}) {
    if (_mapController != null) {
      _mapController!.move(location, zoom ?? 14.0);
    }
  }

  /// Clear error
  void clearError() {
    _setError(null);
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
