import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class ProductsProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  double _minPrice = 0;
  double _maxPrice = 1000;

  List<ProductModel> get products => _filteredProducts;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;

  ProductsProvider() {
    _loadProducts();
    _loadCategories();
  }

  void _loadProducts() {
    _firestoreService.getProducts().listen(
      (products) {
        _products = products;
        _applyFilters();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  void _loadCategories() {
    _firestoreService.getCategories().listen(
      (categories) {
        _categories = categories;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      bool matchesCategory = _selectedCategory == 'All' || 
                           product.category == _selectedCategory;
      bool matchesSearch = _searchQuery.isEmpty ||
                          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesPrice = product.price >= _minPrice && product.price <= _maxPrice;
      
      return matchesCategory && matchesSearch && matchesPrice;
    }).toList();
    
    notifyListeners();
  }

  Future<ProductModel?> getProduct(String productId) async {
    try {
      return await _firestoreService.getProduct(productId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.addProduct(product);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.updateProduct(product);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.deleteProduct(productId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> addCategory(CategoryModel category) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.addCategory(category);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}