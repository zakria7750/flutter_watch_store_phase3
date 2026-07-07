enum WatchGender { men, women }

/// Maps directly from dummyjson.com API response.
/// Also supports JSON serialization for local caching and favorites persistence.
class Watch {
  final int id;
  final String title;
  final String brand;
  final double price;
  final double discountPercentage;
  final String description;
  final String thumbnail;
  final List<String> images;
  final WatchGender gender;
  final double rating;
  final int stock;

  const Watch({
    required this.id,
    required this.title,
    required this.brand,
    required this.price,
    required this.discountPercentage,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.gender,
    required this.rating,
    required this.stock,
  });

  // ─── Computed properties ────────────────────────────────────────────────────
  String get name => title;
  String get genderLabel => gender == WatchGender.men ? 'Men' : 'Women';
  String get priceFormatted => '\$${price.toStringAsFixed(2)}';
  bool get hasDiscount => discountPercentage > 0.5;
  String get idStr => id.toString();

  /// Original price before discount
  double get originalPrice =>
      hasDiscount ? price / (1 - discountPercentage / 100) : price;

  int get discountPercent =>
      hasDiscount ? discountPercentage.round() : 0;

  // ─── Deserialize from dummyjson API JSON ────────────────────────────────────
  factory Watch.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] as String? ?? '');
    return Watch(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      brand: json['brand'] as String? ?? 'Unknown',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      gender: category.contains('womens')
          ? WatchGender.women
          : WatchGender.men,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );
  }

  // ─── Serialize to JSON (for local caching / favorites) ──────────────────────
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'brand': brand,
        'price': price,
        'discountPercentage': discountPercentage,
        'description': description,
        'thumbnail': thumbnail,
        'images': images,
        'category':
            gender == WatchGender.men ? 'mens-watches' : 'womens-watches',
        'rating': rating,
        'stock': stock,
      };
}
