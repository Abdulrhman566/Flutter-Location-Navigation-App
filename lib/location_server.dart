import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationServer {
  // Get the user's current location.
  Future<Position> determineIntialPostion() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. Enable it in app settings.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  // Listen to location changes.
  Stream<Position> getPostion() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  // Convert coordinates into a readable address.
  Future<String> getLocationName(LatLng location) async {
    try {
      final url = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': location.latitude.toString(),
        'lon': location.longitude.toString(),
        'zoom': '18',
        'addressdetails': '1',
      });

      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'User-Agent': 'FlutterLocationApp/1.0',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Address service error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      final address = data['address'];

      if (address == null) {
        return data['display_name']?.toString() ?? 'Unknown location';
      }

      final List<String> parts = [
        address['road'],
        address['neighbourhood'],
        address['suburb'],
        address['village'],
        address['town'],
        address['city'],
        address['county'],
        address['state'],
        address['country'],
      ].whereType<String>().where((e) => e.isNotEmpty).toList();

      if (parts.isNotEmpty) {
        return parts.toSet().join(', ');
      }

      return data['display_name']?.toString() ?? 'Unknown location';
    } catch (e) {
      print('GET LOCATION NAME ERROR: $e');
      return 'Unable to get location name';
    }
  }

  // Get route coordinates from OSRM.
  Future<List<LatLng>> getRouteCoordinates(
    LatLng start,
    LatLng destination,
  ) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${start.longitude},${start.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    final response = await http.get(url).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch route: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (data['code'] != 'Ok' ||
        data['routes'] == null ||
        (data['routes'] as List).isEmpty) {
      throw Exception('No route found.');
    }

    final List coordinates = data['routes'][0]['geometry']['coordinates'];

    return coordinates.map<LatLng>((coordinate) {
      return LatLng(
        (coordinate[1] as num).toDouble(),
        (coordinate[0] as num).toDouble(),
      );
    }).toList();
  }

  // Open Google Maps.
  Future<void> openGoogleMaps({LatLng? destination, LatLng? origin}) async {
    final Uri uri;

    if (destination != null) {
      final parameters = <String, String>{
        'api': '1',
        'destination': '${destination.latitude},${destination.longitude}',
        'travelmode': 'driving',
      };

      if (origin != null) {
        parameters['origin'] = '${origin.latitude},${origin.longitude}';
      }

      uri = Uri.https('www.google.com', '/maps/dir/', parameters);
    } else {
      final position = await determineIntialPostion();

      uri = Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '${position.latitude},${position.longitude}',
      });
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened) {
      throw Exception('Unable to open Google Maps.');
    }
  }
}
