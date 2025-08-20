import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';

enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

class OrderModel {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime orderDate;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    try {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      
      // Handle items field more robustly
      List<CartItemModel> items = [];
      if (data['items'] != null) {
        if (data['items'] is List) {
          List<dynamic> itemsData = data['items'] as List<dynamic>;
          items = itemsData
              .where((item) => item is Map<String, dynamic>)
              .map((item) => CartItemModel.fromFirestore(item as Map<String, dynamic>))
              .toList();
        } else {
          // If items is not a List (might be corrupted data), create empty list
          print('Warning: items field is not a List for order ${doc.id}');
          items = [];
        }
      }

      // Handle orderDate more robustly
      DateTime orderDate;
      if (data['orderDate'] is Timestamp) {
        orderDate = (data['orderDate'] as Timestamp).toDate();
      } else if (data['orderDate'] is String) {
        orderDate = DateTime.tryParse(data['orderDate']) ?? DateTime.now();
      } else {
        orderDate = DateTime.now();
      }

      return OrderModel(
        id: doc.id,
        userId: data['userId'] ?? '',
        items: items,
        totalAmount: (data['totalAmount'] ?? 0).toDouble(),
        status: _parseOrderStatus(data['status']),
        orderDate: orderDate,
      );
    } catch (e) {
      print('Error parsing order ${doc.id}: $e');
      // Return a default order if parsing fails
      return OrderModel(
        id: doc.id,
        userId: '',
        items: [],
        totalAmount: 0.0,
        status: OrderStatus.pending,
        orderDate: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toFirestore()).toList(),
      'totalAmount': totalAmount,
      'status': status.toString().split('.').last,
      'orderDate': Timestamp.fromDate(orderDate),
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    List<CartItemModel>? items,
    double? totalAmount,
    OrderStatus? status,
    DateTime? orderDate,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
    );
  }

  static OrderStatus _parseOrderStatus(String? status) {
    switch (status) {
      case 'pending':
        return OrderStatus.pending;
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  String get statusDisplayName {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}