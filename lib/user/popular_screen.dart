import 'package:flutter/material.dart';

// Color Definitions
const Color _kPrimaryColor = Color(0xFF00C79A);
const Color _kCardBackground = Color(0xFFE6F8F3);
const Color _kCardBorder = Color(0xFFC0EBE1);

// Placeholder Data for the Stores (USED AS THE SOURCE OF TRUTH)
// NOTE: I've added a dummy image path that you should replace with real asset paths.
const List<Map<String, String>> popularStores = [
  {
    'title': 'Al-Noor Meats',
    'subtitle': 'Greenwood | 1.2 mi',
    'rating': '4.9',
    'status': 'Verified',
    'imagePath': 'assets/images/al_noor_meats.jpg', // Placeholder image 1
  },
  {
    'title': 'PureHalal Butchery',
    'subtitle': 'Oakwood | 0.8 mi',
    'rating': '4.8',
    'status': 'Verified',
    'imagePath': 'assets/images/purehalal_butcher.jpg', // Placeholder image 2
  },
  {
    'title': 'MeatHub Express',
    'subtitle': 'Downtown | 2.5 mi',
    'rating': '4.7',
    'status': 'Verified',
    'imagePath': 'assets/images/meathub_express.jpg', // Placeholder image 3
  },
  {
    'title': 'Halal Fresh Supplies',
    'subtitle': 'Northgate | 1.5 mi',
    'rating': '4.6',
    'status': 'Verified',
    'imagePath': 'assets/images/al_noor_meats.jpg', 
  },
  {
    'title': 'The Butcher Block',
    'subtitle': 'West End | 3.1 mi',
    'rating': '4.5',
    'status': 'Verified',
    'imagePath': 'assets/images/purehalal_butcher.jpg',
  },
];


// --- 1. Store List Item Widget (Vertical Card) ---
class _StoreListItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String rating;
  final String status;
  // --- NEW: Image Path ---
  final String backgroundImagePath;

  const _StoreListItem({
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.status,
    required this.backgroundImagePath, // --- NEW PARAMETER ---
  });

  @override
  Widget build(BuildContext context) {
    // Determine screen height for proportional card size
    double screenHeight = MediaQuery.of(context).size.height;
    // Set height to be about one-third of the screen height for "almost two cards" visibility
    // 250px is a good static height that allows ~2.5 cards on a standard screen
    const double cardHeight = 215; 

    return Container(
      height: cardHeight, // --- INCREASED HEIGHT ---
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 26.0),
      
      decoration: BoxDecoration(
        color: _kCardBackground, // Fallback color
        borderRadius: BorderRadius.circular(15),
        
        // --- ADDED BACKGROUND IMAGE DECORATION ---
        image: DecorationImage(
          image: AssetImage(backgroundImagePath), // Use AssetImage for background
          fit: BoxFit.cover, // Fills the container
          alignment: Alignment.center,
        ),

        border: Border.all(
          color: _kPrimaryColor.withOpacity(0.5), // Light border
          width: 1.5,
        ),
        boxShadow: [
          // Subtle shadow to lift the card
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      
      // --- Use Stack to layer image, overlay, and text content ---
      child: Stack(
        children: [
          // --- Image Overlay (Gradient for better text readability) ---
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15), 
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Dark gradient at the bottom to ensure white text is visible
                colors: [
                  Colors.black.withOpacity(0.0), // Fully transparent at the top
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.8), // Opaque at the bottom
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
              mainAxisAlignment: MainAxisAlignment.end, // Push content to the bottom
              children: <Widget>[
                // Verification Status Tag (Moved to top right area visually)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _kPrimaryColor, // Solid green background for better visibility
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
                const Spacer(), // Pushes the rest of the content down

                // --- Store Name ---
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24, // Larger title
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // White text
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // --- Subtitle (Location/Distance) ---
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9), // Lighter white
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
                    const Icon(Icons.chevron_right, color: Colors.white, size: 30), // White arrow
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


// --- 2. Main Screen Widget (Minimal changes here, mostly updating the ListView.builder) ---
class PopularStoresScreen extends StatelessWidget {
  const PopularStoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 

      // --- Custom AppBar with Back Arrow (Unchanged) ---
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Popular Stores',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, 
        centerTitle: false, 
      ),

      // --- Body: Vertical List of Cards ---
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subtitle / Description text (Unchanged)
          Padding(
            padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 8.0),
            child: Text(
              'Explore the highest-rated Halal meat providers nearby.',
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
              itemCount: popularStores.length,
              itemBuilder: (context, index) {
                final store = popularStores[index];
                return GestureDetector(
                  onTap: () {
                    // Action when the card is tapped (e.g., navigate to store details)
                    debugPrint('Tapped on ${store['title']}');
                  },
                  // --- UPDATED to pass the new imagePath parameter ---
                  child: _StoreListItem(
                    title: store['title']!,
                    subtitle: store['subtitle']!,
                    rating: store['rating']!,
                    status: store['status']!,
                    backgroundImagePath: store['imagePath']!, // <-- NEW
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