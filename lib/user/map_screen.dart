import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Color Definitions (Consistent)
const Color _kPrimaryColor = Color(0xFF00C79A); 

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Controller for the Google Map
  GoogleMapController? mapController;

  // Initial camera position (e.g., set to a specific location like "King Valley")
  static const CameraPosition _kInitialPosition = CameraPosition(
    target: LatLng(30.7350, 76.7794), // Placeholder coordinates (e.g., Chandigarh, India)
    zoom: 14.0,
  );

  // Set of markers to display on the map
  final Set<Marker> _markers = {
    // A sample marker for one of the stores
    const Marker(
      markerId: MarkerId('store_location'),
      position: LatLng(30.7350, 76.7794),
      infoWindow: InfoWindow(title: 'PureHalal Butchery', snippet: 'Your nearest verified store'),
    ),
  };

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Use a leading back button to match the app's style
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Verified Halal Stores',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, // Remove shadow for a clean look
      ),
      body: Stack(
        children: <Widget>[
          // The Google Map Widget
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: _kInitialPosition,
            markers: _markers, // Display the defined markers
            mapType: MapType.normal,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            zoomControlsEnabled: false, // Often hidden in custom UI
          ),
          
          // You could add a search bar or store list overlay here if needed
          // For now, let's keep it simple.
          
          // Example: A floating search bar
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: _kPrimaryColor),
                  hintText: "Search location or store...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}