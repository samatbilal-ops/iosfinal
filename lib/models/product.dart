class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviews;
  final List<String> tags;
  final List<int> sizes;
  final String description;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.tags,
    required this.sizes,
    required this.description,
    required this.imageUrl,
  });

  /// Used by the local cart cache (jsonEncode).
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'category': category,
        'price': price,
        'oldPrice': oldPrice,
        'rating': rating,
        'reviews': reviews,
        'tags': tags,
        'sizes': sizes,
        'description': description,
        'imageUrl': imageUrl,
      };

  /// Null-safe restore: numbers may be int or double, lists may be missing.
  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        category: json['category'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        oldPrice: (json['oldPrice'] as num?)?.toDouble(),
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
        reviews: (json['reviews'] as num?)?.toInt() ?? 0,
        tags: (json['tags'] as List?)?.whereType<String>().toList() ??
            const <String>[],
        sizes: (json['sizes'] as List?)
                ?.whereType<num>()
                .map((e) => e.toInt())
                .toList() ??
            const <int>[],
        description: json['description'] as String? ?? '',
        imageUrl: json['imageUrl'] as String? ?? '',
      );

  int? get discountPercent =>
      oldPrice == null ? null : (((oldPrice! - price) / oldPrice!) * 100).round();
}
