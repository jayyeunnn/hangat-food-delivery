import 'menu_category.dart';

class Restaurant {
  const Restaurant({
    required this.id,
    required this.ownerId,
    required this.name,
    this.description,
    this.imageUrl,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isOpen,
    required this.rating,
    required this.totalReviews,
    this.distanceKm,
    this.deliveryFee,
    this.categories = const [],
  });

  final String id;
  final String ownerId;
  final String name;
  final String? description;
  final String? imageUrl;
  final String address;
  final double latitude;
  final double longitude;
  final bool isOpen;
  final double rating;
  final int totalReviews;
  final double? distanceKm;
  final int? deliveryFee;
  final List<MenuCategory> categories;

  /// Label kategori ringkas untuk ditampilkan di card (mis. "Nasi · Lauk").
  String get categoryLabel =>
      categories.isEmpty ? '' : categories.map((c) => c.name).take(2).join(' · ');

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String? ?? '',
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      isOpen: json['is_open'] as bool? ?? true,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      deliveryFee: (json['delivery_fee'] as num?)?.toInt(),
      categories: (json['categories'] as List<dynamic>?)
              ?.map((c) => MenuCategory.fromJson(c as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
