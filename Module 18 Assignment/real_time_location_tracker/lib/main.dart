import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Real-Time Location Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];
  LatLng? _currentLatLng;
  Timer? _timer;
  bool _isUpdatingLocation = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  Future<void> _startTracking() async {
    try {
      final bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError('Location services are disabled.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showError(
          permission == LocationPermission.deniedForever
              ? 'Location permission is permanently denied.'
              : 'Location permission is required to track your position.',
        );
        return;
      }

      await _updateLocation();
      _timer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => _updateLocation(),
      );
    } on Exception catch (error) {
      _showError('Unable to start location tracking: $error');
    }
  }

  Future<void> _updateLocation() async {
    if (_isUpdatingLocation || !mounted) return;
    _isUpdatingLocation = true;

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;

      final LatLng newLatLng = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _errorMessage = null;
        _currentLatLng = newLatLng;
        _polylineCoordinates.add(newLatLng);
        _polylines
          ..clear()
          ..add(
            Polyline(
              polylineId: const PolylineId('route'),
              points: List<LatLng>.unmodifiable(_polylineCoordinates),
              color: Colors.blue,
              width: 5,
            ),
          );
        _markers
          ..clear()
          ..add(
            Marker(
              markerId: const MarkerId('currentLocation'),
              position: newLatLng,
              infoWindow: InfoWindow(
                title: 'My current location',
                snippet:
                    'Lat: ${position.latitude}, Long: ${position.longitude}',
              ),
            ),
          );
      });

      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: newLatLng, zoom: 15),
        ),
      );
    } on Exception catch (error) {
      _showError('Unable to get your current location: $error');
    } finally {
      _isUpdatingLocation = false;
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Time Location Tracker'),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(0, 0),
              zoom: 2,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
              final LatLng? currentLatLng = _currentLatLng;
              if (currentLatLng != null) {
                controller.animateCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(target: currentLatLng, zoom: 15),
                  ),
                );
              }
            },
            markers: _markers,
            polylines: _polylines,
          ),
          if (_errorMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Material(
                color: Colors.white,
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
