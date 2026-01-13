import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const String _prefsKey = 'ewaste_items';
  Map<String, int> _items = {};

  // Contoh lokasi pickup (bisa diganti GPS)
  final LatLng _pickupLocation = const LatLng(-6.8797, 109.0423);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);

    if (raw != null) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        setState(() {
          _items = decoded.map(
            (k, v) => MapEntry(k.toString(), v is int ? v : 0),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _items.entries.where((e) => e.value > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pickup Tracking"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // ================= GOOGLE MAP =================
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _pickupLocation,
                zoom: 15,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId("pickup"),
                  position: _pickupLocation,
                  infoWindow: const InfoWindow(title: "Pickup Location"),
                ),
              },
            ),
          ),

          const SizedBox(height: 8),

          // ================= TITLE =================
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "E-waste to be Picked Up",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // ================= LIST ITEM =================
          Expanded(
            child: selected.isEmpty
                ? const Center(child: Text("No e-waste selected"))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: selected.length,
                    itemBuilder: (context, index) {
                      final item = selected[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.recycling,
                            color: Colors.green,
                          ),
                          title: Text(item.key),
                          trailing: Text(
                            "x${item.value}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
