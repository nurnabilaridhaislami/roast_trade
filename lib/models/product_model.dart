class ProductModel {
  final int? id;
  final String name;
  final String category;
  final String roastLevel;
  final String origin;
  final int weightGram;
  final int price;
  final int stock;
  final String description;
  final String imageUrl;
  final int discountPercent;

  int get discountedPrice => (price * (100 - discountPercent) / 100).round();

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.roastLevel,
    required this.origin,
    required this.weightGram,
    required this.price,
    required this.stock,
    required this.description,
    required this.imageUrl,
    this.discountPercent = 0,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final weight = map['weight_gram'] ?? map['weight'];
    final weightText = '$weight'.toLowerCase();
    final weightGram = weight is num
        ? weight.toInt()
        : int.parse(weightText.replaceAll(RegExp(r'[^0-9]'), '')) *
              (weightText.contains('kg') ? 1000 : 1);
    return ProductModel(
      id: (map['id'] as num?)?.toInt(),
      name: map['name'] as String,
      category: map['category'] as String,
      roastLevel: map['roast_level'] as String,
      origin: map['origin'] as String,
      weightGram: weightGram,
      price: (map['price'] as num).toInt(),
      stock: (map['stock'] as num).toInt(),
      description: (map['description'] ?? map['tasting_notes']) as String,
      imageUrl: map['image_url'] as String,
      discountPercent: (map['discount_percent'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'roast_level': roastLevel,
      'origin': origin,
      'weight_gram': weightGram,
      'price': price,
      'discount_percent': discountPercent,
      'stock': stock,
      'description': description,
      'image_url': imageUrl,
    };
  }
}