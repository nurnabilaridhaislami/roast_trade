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
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      roastLevel: map['roast_level'] as String,
      origin: map['origin'] as String,
      weightGram: map['weight_gram'] as int,
      price: map['price'] as int,
      stock: map['stock'] as int,
      description: map['description'] as String,
      imageUrl: map['image_url'] as String,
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
      'stock': stock,
      'description': description,
      'image_url': imageUrl,
    };
  }
}