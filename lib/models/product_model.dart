class ProductModel {
  final int? id;
  final String name;
  final String category;
  final String roastLevel;
  final String origin;
  final String process;
  final int weightGram;
  final int price;
  final int stock;
  final String description;
  final String imageUrl;
  final int discountPercent;
  final bool isActive;

  int get discountedPrice => (price * (100 - discountPercent) / 100).round();

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.roastLevel,
    required this.origin,
    this.process = '',
    required this.weightGram,
    required this.price,
    required this.stock,
    required this.description,
    required this.imageUrl,
    this.discountPercent = 0,
    this.isActive = true,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final weight = map['weight_gram'] ?? map['weight'] ?? 0;
    final weightText = '$weight'.toLowerCase();
    final digits = weightText.replaceAll(RegExp(r'[^0-9]'), '');
    final parsedDigits = digits.isEmpty ? 0 : int.parse(digits);
    final weightGram = weight is num
        ? weight.toInt()
        : parsedDigits * (weightText.contains('kg') ? 1000 : 1);
    return ProductModel(
      id: (map['id'] as num?)?.toInt(),
      name: map['name'] as String,
      category: map['category'] as String,
      roastLevel: map['roast_level'] as String,
      origin: map['origin'] as String,
      process: (map['process'] as String?) ?? '',
      weightGram: weightGram,
      price: (map['price'] as num).toInt(),
      stock: (map['stock'] as num).toInt(),
      description: ((map['description'] ?? map['tasting_notes']) as String?) ?? '',
      imageUrl: (map['image_url'] as String?) ?? '',
      discountPercent: (map['discount_percent'] as num?)?.toInt() ?? 0,
      isActive: (map['is_active'] as num?)?.toInt() != 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'roast_level': roastLevel,
      'origin': origin,
      'process': process,
      'weight_gram': weightGram,
      'price': price,
      'discount_percent': discountPercent,
      'stock': stock,
      'description': description,
      'image_url': imageUrl,
      'is_active': isActive ? 1 : 0,
    };
  }
}
