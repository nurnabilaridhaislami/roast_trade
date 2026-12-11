import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/mock_product_service.dart';

class ProductProvider extends ChangeNotifier {
  final MockProductService _productService = MockProductService();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isLoading = false;

  List<ProductModel> get products => _filteredProducts;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  final List<String> categories = [
    'Semua',
    'Arabica',
    'Robusta',
    'House Blend',
  ];

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    _allProducts = await _productService.getAllProducts();
    _applyFilters();

    _isLoading = false;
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