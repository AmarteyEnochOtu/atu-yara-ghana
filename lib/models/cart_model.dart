import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';

class CartModel {
  final String userId;
  final List<CartItemModel> items;
  final DateTime updatedAt;

  CartModel({
    required this.userId,
    required this.items,
    required this.updatedAt,
  });

  factory CartModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    List<dynamic> itemsData = data['items'] ?? [];
    List<CartItemModel> items = itemsData
        .map((item) => CartItemModel.fromFirestore(item as Map<String, dynamic>))
        .toList();

    return CartModel(
      userId: doc.id,
      items: items,
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'items': items.map((item) => item.toFirestore()).toList(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CartModel copyWith({
    String? userId,
    List<CartItemModel>? items,
    DateTime? updatedAt,
  }) {
    return CartModel(
      userId: userId ?? this.userId,
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get totalAmount {
    return items.fold(0.0, (total, item) => total + item.totalPrice);
  }

  int get totalItems {
    return items.fold(0, (total, item) => total + item.quantity);
  }

  bool get isEmpty => items.isEmpty;
}