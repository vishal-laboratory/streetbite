class ReviewModel {
  final String id;
  final String userId;
  final String vendorId;
  final int rating;
  final String? comment;
  final DateTime timestamp;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.vendorId,
    required this.rating,
    this.comment,
    required this.timestamp,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      userId: json['user_id'],
      vendorId: json['vendor_id'],
      rating: json['rating'],
      comment: json['comment'],
      timestamp: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'vendor_id': vendorId,
      'rating': rating,
      'comment': comment,
    };
  }
}
