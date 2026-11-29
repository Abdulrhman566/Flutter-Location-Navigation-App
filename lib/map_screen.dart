import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'location_server.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocationServer _locationServer = LocationServer();
  final MapController _mapController = MapController();

  StreamSubscription<Position>? _positionSubscription;

  LatLng? _userPosition;
  LatLng? _destination;

  List<LatLng> _route = [];

  String _userLocationName = 'Getting your location...';
  String _destinationName = 'Select a destination on the map';

  bool _isLoading = true;
  bool _isRouteLoading = false;
  bool _isOpeningMaps = false;
  bool _isUserNameLoading = false;
  bool _isDestinationNameLoading = false;
  bool _mapReady = false;

  String? _errorMessage;

  int _userNameRequestId = 0;
  int _destinationNameRequestId = 0;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  // Get the current GPS position.
  Future<void> _initLocation() async {
    try {
      final position = await _locationServer.determineIntialPostion();

      if (!mounted) return;

      final currentLocation = LatLng(position.latitude, position.longitude);

      setState(() {
        _userPosition = currentLocation;
        _isLoading = false;
        _errorMessage = null;
      });

      // Move the map after it has been initialized.
      if (_mapReady) {
        _mapController.move(currentLocation, 16);
      }

      // Get the readable address.
      _getUserLocationName(currentLocation);

      // Start listening for location changes.
      await _startLocationStream();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _userLocationName = 'Location unavailable';
      });

      debugPrint('LOCATION ERROR: $e');
    }
  }

  Future<void> _startLocationStream() async {
    await _positionSubscription?.cancel();

    if (!mounted) return;

    _positionSubscription = _locationServer.getPostion().listen(
      (position) {
        if (!mounted) return;

        final newPosition = LatLng(position.latitude, position.longitude);

        setState(() {
          _userPosition = newPosition;
        });

        // Refresh the route if a destination is selected.
        if (_destination != null) {
          _getRoute();
        }
      },
      onError: (error) {
        debugPrint('LOCATION STREAM ERROR: $error');
      },
    );
  }

  // Get the current location address.
  Future<void> _getUserLocationName(LatLng location) async {
    final requestId = ++_userNameRequestId;

    if (!mounted) return;

    setState(() {
      _isUserNameLoading = true;
    });

    final name = await _locationServer.getLocationName(location);

    if (!mounted || requestId != _userNameRequestId) return;

    setState(() {
      _userLocationName = name;
      _isUserNameLoading = false;
    });
  }

  // Select a destination by tapping the map.
  Future<void> _selectDestination(LatLng location) async {
    if (!mounted) return;

    final requestId = ++_destinationNameRequestId;

    setState(() {
      _destination = location;
      _destinationName = 'Getting destination address...';
      _isDestinationNameLoading = true;
      _route = [];
    });

    final name = await _locationServer.getLocationName(location);

    if (!mounted || requestId != _destinationNameRequestId) return;

    setState(() {
      _destinationName = name;
      _isDestinationNameLoading = false;
    });

    await _getRoute();
  }

  // Get the route from current position to destination.
  Future<void> _getRoute() async {
    final start = _userPosition;
    final destination = _destination;

    if (start == null || destination == null || !mounted) {
      return;
    }

    setState(() {
      _isRouteLoading = true;
    });

    try {
      final route = await _locationServer.getRouteCoordinates(
        start,
        destination,
      );

      if (!mounted) return;

      setState(() {
        _route = route;
        _isRouteLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _route = [];
        _isRouteLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Route error: $e')));
    }
  }

  // Open Google Maps.
  Future<void> _openGoogleMaps() async {
    final destination = _destination;
    final origin = _userPosition;

    if (destination == null) return;

    setState(() {
      _isOpeningMaps = true;
    });

    try {
      await _locationServer.openGoogleMaps(
        destination: destination,
        origin: origin,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningMaps = false;
        });
      }
    }
  }

  void _clearDestination() {
    ++_destinationNameRequestId;

    setState(() {
      _destination = null;
      _destinationName = 'Select a destination on the map';
      _route = [];
      _isDestinationNameLoading = false;
      _isRouteLoading = false;
    });

    if (_userPosition != null && _mapReady) {
      _mapController.move(_userPosition!, 16);
    }
  }

  Widget _buildLocationInfo({
    required IconData icon,
    required Color color,
    required String title,
    required String locationName,
    required bool isLoading,
    LatLng? position,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                if (isLoading)
                  const Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Getting address...'),
                    ],
                  )
                else
                  Text(
                    locationName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (position != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${position.latitude.toStringAsFixed(5)}, '
                    '${position.longitude.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore Map',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'My location',
            onPressed: () {
              if (_userPosition != null && _mapReady) {
                _mapController.move(_userPosition!, 16);
              } else {
                _initLocation();
              }
            },
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(26.8206, 30.8025),
              initialZoom: 6,
              onMapReady: () {
                _mapReady = true;

                if (_userPosition != null && mounted) {
                  _mapController.move(_userPosition!, 16);
                }
              },
              onTap: (tapPosition, point) {
                _selectDestination(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.geolocator_31_10',
              ),

              if (_route.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _route,
                      strokeWidth: 5,
                      color: Colors.blue,
                    ),
                  ],
                ),

              MarkerLayer(
                markers: [
                  if (_userPosition != null)
                    Marker(
                      point: _userPosition!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 38,
                      ),
                    ),

                  if (_destination != null)
                    Marker(
                      point: _destination!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 42,
                      ),
                    ),
                ],
              ),
            ],
          ),

          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.25),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 15),
                          const Text('Getting your location...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          if (_errorMessage != null && !_isLoading)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                      TextButton(
                        onPressed: _initLocation,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (_isRouteLoading)
            const Positioned(
              top: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Finding route...'),
                    ],
                  ),
                ),
              ),
            ),

          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Location Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildLocationInfo(
                      icon: Icons.my_location,
                      color: Colors.blue,
                      title: 'Your current location',
                      locationName: _userLocationName,
                      isLoading: _isUserNameLoading,
                      position: _userPosition,
                    ),

                    const Divider(),

                    _buildLocationInfo(
                      icon: Icons.location_on,
                      color: Colors.red,
                      title: 'Destination',
                      locationName: _destinationName,
                      isLoading: _isDestinationNameLoading,
                      position: _destination,
                    ),

                    if (_destination != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isOpeningMaps
                                  ? null
                                  : _openGoogleMaps,
                              icon: _isOpeningMaps
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.navigation),
                              label: const Text('Navigate'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.filled(
                            onPressed: _clearDestination,
                            icon: const Icon(Icons.close),
                            tooltip: 'Clear destination',
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 4),
                    const Text(
                      'Tap anywhere on the map to select a destination.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    ++_userNameRequestId;
    ++_destinationNameRequestId;

    _positionSubscription?.cancel();

    super.dispose();
  }
}
