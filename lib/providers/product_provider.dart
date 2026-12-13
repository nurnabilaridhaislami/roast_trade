import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  Set<int> _favoriteIds = {};
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<ProductModel> get products => _filteredProducts;
  List<ProductModel> get allProducts => List.unmodifiable(_allProducts);
  List<ProductModel> get favoriteProducts => _allProducts
      .where((product) => product.id != null && isFavorite(product.id!))
      .toList();
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final List<String> categories = [
    'Semua',
    'Arabica',
    'Robusta',
    'House Blend',
  ];

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProducts = await _productService.getAllProducts();
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ProductModel?> getProductById(int id) =>
      _productService.getProductById(id);

  Future<void> updateDiscount(int productId, int discountPercent) async {
    await _productService.updateDiscount(productId, discountPercent);
    await loadProducts();
  }

  Future<void> updatePrice(int productId, int price) async {
    await _productService.updatePrice(productId, price);
    await loadProducts();
  }

  Future<void> updateStock(int productId, int stock) async {
    await _productService.updateStock(productId, stock);
    await loadProducts();
  }

  Future<void> createProduct({
    required String name,
    required String category,
    required String origin,
    required String process,
    required String roastLevel,
    required String tastingNotes,
    required int weightGram,
    required int price,
    required int stock,
    required String imageUrl,
    int discountPercent = 0,
  }) async {
    await _productService.createProduct(
      name: name,
      category: category,
      origin: origin,
      process: process,
      roastLevel: roastLevel,
      tastingNotes: tastingNotes,
      weightGram: weightGram,
      price: price,
      stock: stock,
      imageUrl: imageUrl,
      discountPercent: discountPercent,
    );
    await loadProducts();
  }

  Future<void> updateProduct({
    required int productId,
    required String name,
    required String category,
    required String origin,
    required String process,
    required String roastLevel,
    required String tastingNotes,
    required int weightGram,
    required int price,
    required int stock,
    required String imageUrl,
    int discountPercent = 0,
  }) async {
    await _productService.updateProduct(
      productId: productId,
      name: name,
      category: category,
      origin: origin,
      process: process,
      roastLevel: roastLevel,
      tastingNotes: tastingNotes,
      weightGram: weightGram,
      price: price,
      stock: stock,
      imageUrl: imageUrl,
      discountPercent: discountPercent,
    );
    await loadProducts();
  }

  Future<void> deleteProduct(int productId) async {
    await _productService.deleteProduct(productId);
    _favoriteIds.remove(productId);
    await loadProducts();
  }

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  Future<void> loadFavorites(int userId) async {
    _favoriteIds = {};
    try {
      _favoriteIds = await _productService.getFavoriteIds(userId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(int userId, int productId) async {
    await _productService.toggleFavorite(userId, productId);
    if (!_favoriteIds.add(productId)) _favoriteIds.remove(productId);
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void searchProducts(String query) {
    _searchQuery = query.toLowerCase().trim();
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _allProducts.where((product) {
      final matchesCategory = _selectedCategory == 'Semua' ||
          product.category.toLowerCase() == _selectedCategory.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery) ||
          product.origin.toLowerCase().contains(_searchQuery) ||
          product.roastLevel.toLowerCase().contains(_searchQuery);

      return matchesCategory && matchesSearch;
    }).toList();
  }
}