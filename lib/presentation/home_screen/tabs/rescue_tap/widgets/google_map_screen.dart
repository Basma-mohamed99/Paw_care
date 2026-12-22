import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Lets the user tap the map to choose where the animal is.
/// Pops with the chosen [LatLng] (or null if the user goes back).
class GoogleMapScreen extends StatefulWidget {
  const GoogleMapScreen({super.key});

  @override
  State<GoogleMapScreen> createState() => _GoogleMapScreenState();
}

class _GoogleMapScreenState extends State<GoogleMapScreen> {
  static const LatLng _cairo = LatLng(30.0444, 31.2357);

  LatLng? _picked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose location')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition:
            const CameraPosition(target: _cairo, zoom: 12),
            onTap: (position) => setState(() => _picked = position),
            markers: {
              if (_picked != null)
                Marker(markerId: const MarkerId('rescue'), position: _picked!),
            },
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: ElevatedButton(
                onPressed:
                _picked == null ? null : () => Navigator.pop(context, _picked),
                child: Text(_picked == null
                    ? 'Tap the map to pick a spot'
                    : 'Confirm location'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
