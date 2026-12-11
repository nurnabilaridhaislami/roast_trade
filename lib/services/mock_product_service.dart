import '../models/product_model.dart';

class MockProductService {
  final List<ProductModel> _dummyProducts = [
    ProductModel(
      id: 1,
      name: 'Aceh Gayo Arabica',
      category: 'Arabica',
      roastLevel: 'Medium',
      origin: 'Aceh Tengah',
      weightGram: 250,
      price: 75000,
      stock: 20,
      description: 'Biji kopi Arabica khas dataran tinggi Gayo dengan aroma rempah dan rasa cokelat hitam.',
      imageUrl: 'assets/images/gayo.png',
    ),
    ProductModel(
      id: 2,
      name: 'Flores Bajawa',
      category: 'Arabica',
      roastLevel: 'Medium',
      origin: 'Nusa Tenggara Timur',
      weightGram: 250,
      price: 80000,
      stock: 15,
      description: 'Memiliki cita rasa kacang panggang, karamel lembut, dan tingkat keasaman yang seimbang.',
      imageUrl: 'assets/images/bajawa.png',
    ),
    ProductModel(
      id: 3,
      name: 'Toraja Sapan',
      category: 'Arabica',
      roastLevel: 'Dark',
      origin: 'Sulawesi Selatan',
      weightGram: 500,
      price: 145000,
      stock: 12,
      description: 'Karakter rasa kuat dengan sentuhan herbal, cokelat pekat, dan aftertaste yang bersih.',
      imageUrl: 'assets/images/toraja.png',
    ),
    ProductModel(
      id: 4,
      name: 'Bali Kintamani',
      category: 'Arabica',
      roastLevel: 'Light',
      origin: 'Bali',
      weightGram: 250,
      price: 78000,
      stock: 18,
      description: 'Cocok untuk seduh manual dengan rasa segar buah jeruk dan aroma bunga yang wangi.',
      imageUrl: 'assets/images/kintamani.png',
    ),
    ProductModel(
      id: 5,
      name: 'Lampung Robusta Gold',
      category: 'Robusta',
      roastLevel: 'Dark',
      origin: 'Lampung',
      weightGram: 500,
      price: 65000,
      stock: 30,
      description: 'Kopi Robusta bertekstur tebal dengan rasa pahit klasik, cocok untuk campuran kopi susu.',
      imageUrl: 'assets/images/lampung.png',
    ),
    ProductModel(
      id: 6,
      name: 'RoastTrade House Blend',
      category: 'House Blend',
      roastLevel: 'Medium-Dark',
      origin: 'Jawa Barat & Sumatra',
      weightGram: 1000,
      price: 195000,
      stock: 10,
      description: 'Racikan khusus Arabica dan Robusta untuk espresso harian dengan crema tebal dan manis.',
      imageUrl: 'assets/images/house_blend.png',
    ),
  ];

  Future<List<ProductModel>> getAllProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _dummyProducts;
  }

  Future<ProductModel?> getProductById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _dummyProducts.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final keyword = query.toLowerCase().trim();
    if (keyword.isEmpty) return _dummyProducts;

    return _dummyProducts.where((item) {
      return item.name.toLowerCase().contains(keyword) ||
          item.origin.toLowerCase().contains(keyword) ||
          item.roastLevel.toLowerCase().contains(keyword);
    }).toList();
  }
}