// lib/core/models/verified_store.dart

class VerifiedStore {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String imageUrl;
  final bool isFeatured;
  final bool isPopular;

  VerifiedStore({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.imageUrl,
    this.isFeatured = false,
    this.isPopular = false,
  });

  // Factory to create a store from Database Map (JSON)
  factory VerifiedStore.fromMap(Map<String, dynamic> map, String documentId) {
    return VerifiedStore(
      id: documentId,
      name: map['name'] ?? 'Unknown Store',
      location: map['location'] ?? 'Unknown Location',
      rating: (map['rating'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      isFeatured: map['isFeatured'] ?? false,
      isPopular: map['isPopular'] ?? false,
    );
  }
}