import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

class CurrentLocationMapScreen extends StatelessWidget {
  // final double latitude;
  // final double longitude;
  //
  // const CurrentLocationMapScreen({
  //   super.key,
  //   required this.latitude,
  //   required this.longitude,
  // });
  //
  // @override
  // Widget build(BuildContext context) {
  //   final LatLng currentLatLng = LatLng(latitude, longitude);
  //
  //   return Scaffold(
  //     appBar: AppBar(title: const Text('Your Current Location')),
  //     body: GoogleMap(
  //       initialCameraPosition: CameraPosition(
  //         target: currentLatLng,
  //         zoom: 15,
  //       ),
  //       markers: {
  //         Marker(
  //           markerId: const MarkerId("Maps"),
  //           position: currentLatLng,
  //         ),
  //       },
  //       myLocationEnabled: true,
  //       myLocationButtonEnabled: true,
  //     ),
  //   );
  // }
  final double latitude;
  final double longitude;

  const CurrentLocationMapScreen({super.key, required this.latitude, required this.longitude});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Maps")),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(latitude, longitude),
          initialZoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            // urlTemplate: 'https://tiles.stadiamaps.com/tiles/alidade_smooth/{z}/{x}/{y}{r}.png',
            userAgentPackageName: 'com.example.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                width: 80.0,
                height: 80.0,
                point: LatLng(latitude, longitude),
                child: Icon(Icons.location_pin, color: Colors.red, size: 40),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
