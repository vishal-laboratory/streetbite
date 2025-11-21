class VendorModel {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final String? category;
  final double? averageRating;
  final int? reviewCount;
  final double? distance; // Calculated on the client side

  VendorModel({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    this.category,
    this.averageRating,
    this.reviewCount,
    this.distance,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imageUrl: json['image_url'],
      category: json['category'],
      averageRating: json['average_rating'] != null ? (json['average_rating'] as num).toDouble() : null,
      reviewCount: json['review_count'] != null ? (json['review_count'] as num).toInt() : null,
    );
  }

  VendorModel copyWith({double? distance}) {
    return VendorModel(
      id: id,
      name: name,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imageUrl: imageUrl,
      category: category,
      averageRating: averageRating,
      reviewCount: reviewCount,
      distance: distance ?? this.distance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'image_url': imageUrl,
      'category': category,
    };
  }
}
