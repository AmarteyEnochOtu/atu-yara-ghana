import 'product_model.dart';

class CartItemModel {
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  CartItemModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  factory CartItemModel.fromProduct(ProductModel product, int quantity) {
    return CartItemModel(
      productId: product.id,
      name: product.name,
      price: product.price,
      imageUrl: product.imageUrl,
      quantity: quantity,
    );
  }

  factory CartItemModel.fromFirestore(Map<String, dynamic> data) {
    try {
      return CartItemModel(
        productId: data['productId']?.toString() ?? '',
        name: data['name']?.toString() ?? '',
        price: _parseDouble(data['price']),
        imageUrl: data['imageUrl']?.toString() ?? '',
        quantity: _parseInt(data['quantity']),
      );
    } catch (e) {
      print('Error parsing cart item: $e');
      // Return a default cart item if parsing fails
      return CartItemModel(
        productId: '',
        name: 'Unknown Product',
        price: 0.0,
        imageUrl: '',
        quantity: 0,
      );
    }
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'quantity': quantity,
    };
  }

  CartItemModel copyWith({
    String? productId,
    String? name,
    double? price,
    String? imageUrl,
    int? quantity,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
    );
  }

  double get totalPrice => price * quantity;
}