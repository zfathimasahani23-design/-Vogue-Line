import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final String imageUrl;
  final double price;
  final int quantity;
  final String selectedSize;
  final String selectedColor;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.selectedSize,
    required this.selectedColor,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
        'selectedSize': selectedSize,
        'selectedColor': selectedColor,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productId: json['productId'] ?? '',
        productName: json['productName'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        quantity: json['quantity'] ?? 1,
        selectedSize: json['selectedSize'] ?? '',
        selectedColor: json['selectedColor'] ?? '',
      );
}

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final Map<String, dynamic> shippingAddress;
  final double subtotal;
  final double shipping;
  final double total;
  final String status; // pending, confirmed, shipped, delivered
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.shippingAddress,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'items': items.map((i) => i.toJson()).toList(),
        'shippingAddress': shippingAddress,
        'subtotal': subtotal,
        'shipping': shipping,
        'total': total,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final json = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: json['userId'] ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      shippingAddress:
          json['shippingAddress'] as Map<String, dynamic>? ?? {},
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      shipping: (json['shipping'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'pending',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String get statusLabel {
    switch (status) {
      case 'confirmed':
        return 'Confirmed';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }
}
