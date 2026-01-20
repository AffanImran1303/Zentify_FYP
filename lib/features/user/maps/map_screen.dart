import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:zentify/core/constants/app_colors.dart';

const String _stadiamapsApiKey = "4228b154-7511-4d23-b4e9-82d568339f3a";

class HalalStore {
  final String name;
  final String address;
  final LatLng location;
  final double rating;
  final String imagePath;
  final String timing;

  HalalStore({
    required this.name,
    required this.address,
    required this.location,
    required this.rating,
    this.timing = "09:00 AM - 10:00 PM",
    this.imagePath = "assets/images/al_noor_meats.jpg",
  });
}

class HalalMeatMapScreen extends StatefulWidget {
  const HalalMeatMapScreen({super.key});

  @override
  State<HalalMeatMapScreen> createState() => _HalalMeatMapScreenState();
}

class _HalalMeatMapScreenState extends State<HalalMeatMapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final DraggableScrollableController _sheetController = DraggableScrollableController();

  static const LatLng _initialCenter = LatLng(40.7128, -74.0060);
  List<dynamic> _suggestions = [];
  Timer? _debounce;
  HalalStore? _selectedStore;

  final List<HalalStore> _nycStores = [
    HalalStore(name: "Balady Market", address: "7128 5th Ave, Brooklyn, NY 11209", location: const LatLng(40.6325, -74.0264), rating: 4.7),
    HalalStore(name: "Mina Bazar Supermarket", address: "71-10 35th Ave, Jackson Heights, NY 11372", location: const LatLng(40.7512, -73.8945), rating: 4.5),
    HalalStore(name: "Al-Noor Meats", address: "160-02 Hillside Ave, Jamaica, NY 11432", location: const LatLng(40.7082, -73.8015), rating: 4.6),
    HalalStore(name: "Aftab Supermarket", address: "144-01 Hillside Ave, Jamaica, NY 11435", location: const LatLng(40.7039, -73.8122), rating: 4.4),
    HalalStore(name: "Deshi Foods", address: "37-15 55th St, Woodside, NY 11377", location: const LatLng(40.7483, -73.9095), rating: 4.3),
  ];

  void _selectStore(HalalStore store) {
    setState(() {
      _selectedStore = store;
      _searchController.text = store.name;
      _suggestions = [];
    });
    _mapController.move(store.location, 16.0);
    FocusScope.of(context).unfocus();
    
    _sheetController.animateTo(
      0.6, 
      duration: const Duration(milliseconds: 400), 
      curve: Curves.easeOutBack
    );
  }

  void _toggleDrawer() {
    double currentSize = _sheetController.size;
    if (currentSize > 0.4) {
      _sheetController.animateTo(0.15, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _sheetController.animateTo(0.6, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  Future<void> _fetchSuggestions(String query) async {
    if (query.isEmpty) { setState(() => _suggestions = []); return; }
    final url = Uri.parse('https://api.stadiamaps.com/geocoding/v1/autocomplete?text=$query&api_key=$_stadiamapsApiKey&boundary.country=USA&boundary.rect=-74.259,40.477,-73.700,40.917');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() => _suggestions = data['features']);
      }
    } catch (e) { debugPrint("Geocoding Error: $e"); }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _fetchSuggestions(query));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: 12.0,
              onTap: (_, __) => setState(() => _selectedStore = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tiles.stadiamaps.com/tiles/alidade_smooth/{z}/{x}/{y}{r}.png?api_key={apiKey}',
                additionalOptions: {'apiKey': _stadiamapsApiKey},
              ),
              MarkerLayer(
                markers: _nycStores.map((store) {
                  bool isSelected = _selectedStore?.name == store.name;
                  return Marker(
                    point: store.location,
                    width: isSelected ? 160 : 40,
                    height: isSelected ? 100 : 40,
                    alignment: Alignment.topCenter,
                    child: isSelected
                        ? _buildPinCard(store, textTheme)
                        : GestureDetector(
                            onTap: () => _selectStore(store),
                            child: const Icon(Icons.location_on, color: Colors.redAccent, size: 35),
                          ),
                  );
                }).toList(),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                children: [
                  _buildHeader(textTheme),
                  const SizedBox(height: 15),
                  _buildSearchBar(textTheme),
                  if (_suggestions.isNotEmpty) _buildSuggestionList(textTheme),
                ],
              ),
            ),
          ),
          _buildBottomDrawer(textTheme),
        ],
      ),
    );
  }

  Widget _buildPinCard(HalalStore store, TextTheme textTheme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                store.name, 
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 12), 
                overflow: TextOverflow.ellipsis
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                  Text(" ${store.rating}", style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
        const Icon(Icons.location_on, color: AppColors.primary, size: 35),
      ],
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return Row(
      children: [
        // Back Button "Island"
        CircleAvatar(
          backgroundColor: Colors.white,
          radius: 22, // Fixed radius to match the text box height
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 18), 
            onPressed: () => Navigator.pop(context)
          ),
        ),
        const SizedBox(width: 8),
        // Title "Island"
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25), // Pill shape
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, 
              mainAxisSize: MainAxisSize.max,
              children: [
                Text(
                  'Halal Meat NYC', 
                  style: textTheme.titleLarge?.copyWith(fontSize: 16, height: 1.2),
                ),
                const SizedBox(height: 6),
                Text(
                  'Verified Meat Locations', 
                  style: textTheme.bodySmall?.copyWith(fontSize: 10, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(TextTheme textTheme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16), 
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 5))]
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: textTheme.bodyMedium,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary), 
          hintText: "Search areas...", 
          hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15)
        ),
      ),
    );
  }

  Widget _buildSuggestionList(TextTheme textTheme) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _suggestions.length,
        itemBuilder: (context, index) => ListTile(
          title: Text(_suggestions[index]['properties']['label'], style: textTheme.bodyMedium),
          onTap: () {
            final coords = _suggestions[index]['geometry']['coordinates'];
            _mapController.move(LatLng(coords[1], coords[0]), 15.0);
            setState(() => _suggestions = []);
          },
        ),
      ),
    );
  }

  Widget _buildBottomDrawer(TextTheme textTheme) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.25,
      minChildSize: 0.15,
      maxChildSize: 0.9,
      snap: true,
      snapSizes: const [0.25, 0.6, 0.9],
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 2)],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: _toggleDrawer,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    _buildDrawerHandle(),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(
                child: _selectedStore == null
                    ? _buildAllStoresList(scrollController, textTheme)
                    : _buildStoreDetailView(_selectedStore!, scrollController, textTheme),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawerHandle() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      height: 4, width: 40,
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildAllStoresList(ScrollController scrollController, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Text("Nearby Verified Stores", style: textTheme.titleLarge),
        ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _nycStores.length,
            itemBuilder: (context, index) => _buildStoreMiniCard(_nycStores[index], textTheme),
          ),
        ),
      ],
    );
  }

  Widget _buildStoreMiniCard(HalalStore store, TextTheme textTheme) {
    return GestureDetector(
      onTap: () => _selectStore(store),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(store.imagePath, width: 75, height: 75, fit: BoxFit.cover),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.name, style: textTheme.titleLarge?.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(store.address, style: textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      Text(" ${store.rating}", style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
                      const Spacer(),
                      Text("Verified", style: textTheme.labelLarge?.copyWith(color: AppColors.primary, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreDetailView(HalalStore store, ScrollController scrollController, TextTheme textTheme) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("STORE DETAILS", style: textTheme.labelLarge?.copyWith(letterSpacing: 1.5, color: AppColors.primary)),
            IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _selectedStore = null)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(store.imagePath, width: 100, height: 100, fit: BoxFit.cover),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.name, style: textTheme.displayMedium?.copyWith(fontSize: 22)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                      Text(" ${store.rating}", style: textTheme.titleLarge?.copyWith(fontSize: 18)),
                      const SizedBox(width: 10),
                      const Icon(Icons.verified_rounded, color: AppColors.primary, size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        _buildInfoRow(Icons.location_on_rounded, "Address", store.address, textTheme),
        const SizedBox(height: 20),
        _buildInfoRow(Icons.access_time_filled_rounded, "Opening Hours", store.timing, textTheme),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () {},
          child: const Text("Get Directions"),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value, TextTheme textTheme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text(value, style: textTheme.bodySmall?.copyWith(height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }
}