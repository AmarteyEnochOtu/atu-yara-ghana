import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

class CartProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  CartModel? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  CartModel? get cart => _cart;
  List<CartItemModel> get items => _cart?.items ?? [];
  int get itemCount => _cart?.totalItems ?? 0;
  double get totalAmount => _cart?.totalAmount ?? 0.0;
  bool get isEmpty => _cart?.isEmpty ?? true;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void loadCart(String userId) async {
    _setLoading(true);
    _clearError();
    
    try {
      _cart = await _firestoreService.getCart(userId);
      _cart ??= CartModel(
        userId: userId,
        items: [],
        updatedAt: DateTime.now(),
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> addToCart(ProductModel product, int quantity) async {
    if (_cart == null) return;
    
    _clearError();
    
    try {
      List<CartItemModel> updatedItems = List.from(_cart!.items);
      
      int existingIndex = updatedItems.indexWhere(
        (item) => item.productId == product.id,
      );
      
      if (existingIndex >= 0) {
        updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
          quantity: updatedItems[existingIndex].quantity + quantity,
        );
      } else {
        updatedItems.add(CartItemModel.fromProduct(product, quantity));
      }
      
      _cart = _cart!.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );
      
      await _firestoreService.updateCart(_cart!);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> removeFromCart(String productId) async {
    if (_cart == null) return;
    
    _clearError();
    
    try {
      List<CartItemModel> updatedItems = _cart!.items
          .where((item) => item.productId != productId)
          .toList();
      
      _cart = _cart!.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );
      
      await _firestoreService.updateCart(_cart!);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (_cart == null) return;
    
    _clearError();
    
    try {
      if (quantity <= 0) {
        await removeFromCart(productId);
        return;
      }
      
      List<CartItemModel> updatedItems = _cart!.items.map((item) {
        if (item.productId == productId) {
          return item.copyWith(quantity: quantity);
        }
        return item;
      }).toList();
      
      _cart = _cart!.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );
      
      await _firestoreService.updateCart(_cart!);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> clearCart() async {
    if (_cart == null) return;
    
    _clearError();
    
    try {
      await _firestoreService.clearCart(_cart!.userId);
      _cart = _cart!.copyWith(
        items: [],
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  int getItemQuantity(String productId) {
    if (_cart == null) return 0;
    
    try {
      CartItemModel item = _cart!.items
          .firstWhere((item) => item.productId == productId);
      return item.quantity;
    } catch (e) {
      return 0;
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