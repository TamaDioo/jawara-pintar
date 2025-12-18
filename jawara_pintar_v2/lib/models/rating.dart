class Rating {
  final int? id;
  final int? productId;
  final String? reviewerNik;
  final int? rating; // 1-5 stars
  final String? komentar;
  final DateTime? createdAt;

  Rating({
    this.id,
    this.productId,
    this.reviewerNik,
    this.rating,
    this.komentar,
    this.createdAt,
  });

  factory Rating.fromMap(Map<String, dynamic> map) {
    return Rating(
      id: map['id'],
      productId: map['product_id'],
      reviewerNik: map['reviewer_nik'],
      rating: map['rating'],
      komentar: map['komentar'],
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'reviewer_nik': reviewerNik,
      'rating': rating,
      'komentar': komentar,
    };
  }
}
