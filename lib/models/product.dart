class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.rating,
    required this.reviewCount,
    this.iconDataIndex = 0,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final double rating;
  final int reviewCount;
  final int iconDataIndex;
}
