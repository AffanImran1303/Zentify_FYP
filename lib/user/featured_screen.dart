import 'package:flutter/material.dart';

// --- Color Definitions (Reused from Popular Stores) ---
const Color _kPrimaryColor = Color(0xFF00C79A);
const Color _kCardBackground = Color(0xFFE6F8F3);
const Color _kCardBorder = Color(0xFFC0EBE1);

// --- Placeholder Data for Featured Stores (Adapted from Popular Stores) ---
const List<Map<String, String>> featuredStores = [
  {
    'title': 'The Organic Halal Farm',
    'subtitle': 'Featured | 5.5 mi',
    'rating': '4.9',
    'status': 'Premium', // Changed status to reflect 'Featured'
    'imagePath': 'assets/images/organic_halal_farm.jpg',
  },
  {
    'title': 'Certified Halal Butcher Co.',
    'subtitle': 'Featured | 0.9 mi',
    'rating': '4.8',
    'status': 'Verified',
    'imagePath': 'assets/images/purehalal_butcher.jpg',
  },
  {
    'title': 'MeatHub Express',
    'subtitle': 'Downtown | 2.5 mi',
    'rating': '4.7',
    'status': 'Verified',
    'imagePath': 'assets/images/meathub_express.jpg',
  },
  {
    'title': 'Halal Fresh Supplies',
    'subtitle': 'Northgate | 1.5 mi',
    'rating': '4.6',
    'status': 'Verified',
    'imagePath': 'assets/images/halal_fresh_supplies.jpg',
  },
];


// --- 1. Store List Item Widget (Reused from Popular Stores) ---
// Note: This widget handles the large card design (image background, bottom text, rating).
class _StoreListItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String rating;
  final String status;
  final String backgroundImagePath;

  const _StoreListItem({
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.status,
    required this.backgroundImagePath,
  });

  @override
  Widget build(BuildContext context) {
    // Height optimized to show ~2.5 cards on screen
    const double cardHeight = 215;

    return Container(
      height: cardHeight,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 26.0),
      
      decoration: BoxDecoration(
        color: _kCardBackground,
        borderRadius: BorderRadius.circular(15),
        
        // --- BACKGROUND IMAGE ---
        image: DecorationImage(
          image: AssetImage(backgroundImagePath),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),

        border: Border.all(
          color: _kPrimaryColor.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      
      child: Stack(
        children: [
          // --- Image Overlay (Gradient for better text readability) ---
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15), 
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.0),
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),

          // --- Card Content (Pushed to the Bottom) ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                // Verification Status Tag (Top right area)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        // If status is 'Premium', use a different color for distinction
                        color: status == 'Premium' ? Colors.deepOrange : _kPrimaryColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(), // Pushes the status tag up
                
                // --- Store Name ---
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // --- Subtitle (Location/Distance) ---
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 12),

                // --- Rating and Arrow Icon Row ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          rating,
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white, size: 30),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// --- 2. Featured Stores Screen (Updated) ---
class FeaturedStoresScreen extends StatelessWidget {
  const FeaturedStoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // --- Custom AppBar with Back Arrow ---
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Featured Stores', // Updated Title
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, 
        centerTitle: false, 
      ),

      // --- Body: Vertical List of Cards (Same structure as Popular Stores) ---
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subtitle / Description text (Updated description)
          Padding(
            padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 8.0),
            child: Text(
              'Explore hand-picked, premium Halal meat suppliers and farms.', // Updated subtitle
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          
          // The scrollable list of store cards
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
              itemCount: featuredStores.length, // Use featuredStores data
              itemBuilder: (context, index) {
                final store = featuredStores[index]; // Use featuredStores data
                return GestureDetector(
                  onTap: () {
                    debugPrint('Tapped on ${store['title']}');
                  },
                  child: _StoreListItem(
                    title: store['title']!,
                    subtitle: store['subtitle']!,
                    rating: store['rating']!,
                    status: store['status']!,
                    backgroundImagePath: store['imagePath']!,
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