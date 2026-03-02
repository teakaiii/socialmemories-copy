import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Location picker widget using OpenStreetMap with accurate address display
class LocationPicker extends StatefulWidget {
  final LatLng? initialLocation;

  const LocationPicker({
    super.key,
    this.initialLocation,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  MapController? _mapController;
  LatLng? _selectedLocation;
  List<Marker> _markers = [];
  bool _isLoading = false;
  String _selectedAddress = 'Selecting address...';

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    if (_selectedLocation != null) {
      _addMarker(_selectedLocation!);
      _getAddress(_selectedLocation!);
    }
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      final currentLocation = LatLng(position.latitude, position.longitude);
      setState(() {
        _selectedLocation = currentLocation;
        _addMarker(currentLocation);
      });

      await _getAddress(currentLocation);

      // Move map to current location
      if (_mapController != null) {
        _mapController!.move(currentLocation, 15.0);
      }
    } catch (e) {
      // Use default location
      final defaultLocation = const LatLng(37.7749, -122.4194);
      setState(() {
        _selectedLocation = defaultLocation;
        _addMarker(defaultLocation);
      });
      await _getAddress(defaultLocation);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getAddress(LatLng position) async {
    try {
      setState(() {
        _selectedAddress = 'Getting address...';
      });

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, 
        position.longitude,
      );
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        List<String> addressParts = [];
        
        // Build address components in order of preference
        if (place.name?.isNotEmpty == true && place.name != place.street) {
          addressParts.add(place.name!);
        }
        if (place.street?.isNotEmpty == true) {
          addressParts.add(place.street!);
        }
        if (place.subLocality?.isNotEmpty == true) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality?.isNotEmpty == true) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea?.isNotEmpty == true) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.postalCode?.isNotEmpty == true) {
          addressParts.add(place.postalCode!);
        }
        if (place.country?.isNotEmpty == true) {
          addressParts.add(place.country!);
        }
        
        String address = addressParts.join(', ');
        
        // Clean up address
        if (address.endsWith(', ')) {
          address = address.substring(0, address.length - 2);
        }
        
        // If address is still empty, provide a meaningful fallback
        if (address.isEmpty) {
          address = 'Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
        }
        
        setState(() {
          _selectedAddress = address;
        });
      } else {
        setState(() {
          _selectedAddress = 'Precise Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
        });
      }
    } catch (e) {
      setState(() {
        _selectedAddress = 'Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
      });
    }
  }

  void _addMarker(LatLng position) {
    _markers = [
      Marker(
        point: position,
        width: 40,
        height: 40,
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFF66BB6A),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.place,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    ];
  }

  void _selectLocation(LatLng position) {
    setState(() {
      _selectedLocation = position;
      _addMarker(position);
      _selectedAddress = 'Getting address...';
    });
    _getAddress(position);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        backgroundColor: Color(0xFF66BB6A),
        foregroundColor: Colors.white,
        actions: [
          if (_selectedLocation != null)
            TextButton(
              onPressed: () => Navigator.pop(context, _selectedLocation),
              child: const Text('Done'),
            ),
        ],
      ),
      body: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation ?? const LatLng(37.7749, -122.4194),
              initialZoom: 15.0,
              onTap: (tapPosition, point) {
                _selectLocation(point);
              },
            ),
            children: [
              // OpenStreetMap tile layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.social_memories',
              ),
              
              // Location markers
              MarkerLayer(
                markers: _markers,
              ),
            ],
          ),

          // Loading indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF66BB6A)),
              ),
            ),

          // Address info
          if (_selectedLocation != null)
            Positioned(
              bottom: 100,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selected Location',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedAddress,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Current location button
          Positioned(
            top: 80,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              onPressed: _getCurrentLocation,
              backgroundColor: Colors.white,
              child: const Icon(
                Icons.my_location,
                color: Color(0xFF66BB6A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
