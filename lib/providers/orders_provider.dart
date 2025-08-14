import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/cart_model.dart';
import '../services/firestore_service.dart';

class OrdersProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<OrderModel> _userOrders = [];
  List<OrderModel> _allOrders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get userOrders => _userOrders;
  List<OrderModel> get allOrders => _allOrders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void loadUserOrders(String userId) {
    _firestoreService.getUserOrders(userId).listen(
      (orders) {
        _userOrders = orders;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  void loadAllOrders() {
    _firestoreService.getAllOrders().listen(
      (orders) {
        _allOrders = orders;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  Future<bool> createOrder(CartModel cart) async {
    _setLoading(true);
    _clearError();
    
    try {
      OrderModel order = OrderModel(
        id: '',
        userId: cart.userId,
        items: cart.items,
        totalAmount: cart.totalAmount,
        status: OrderStatus.pending,
        orderDate: DateTime.now(),
      );
      
      await _firestoreService.createOrder(order);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.updateOrderStatus(orderId, status);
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