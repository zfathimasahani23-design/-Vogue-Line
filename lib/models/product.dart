import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> images;
  final String category;
  final List<String> sizes;
  final List<String> colors;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.images,
    required this.category,
    required this.sizes,
    required this.colors,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'images': images,
        'category': category,
        'sizes': sizes,
        'colors': colors,
      };

  factory Product.fromJson(String id, Map<String, dynamic> json) => Product(
        id: id,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        imageUrl: json['imageUrl'] ?? '',
        images: List<String>.from(json['images'] ?? []),
        category: json['category'] ?? '',
        sizes: List<String>.from(json['sizes'] ?? []),
        colors: List<String>.from(json['colors'] ?? []),
      );

  factory Product.fromFirestore(DocumentSnapshot doc) =>
      Product.fromJson(doc.id, doc.data() as Map<String, dynamic>);
}

class Category {
  final String id;
  final String name;
  final String imageUrl;

  Category({required this.id, required this.name, required this.imageUrl});

  Map<String, dynamic> toJson() => {
        'name': name,
        'imageUrl': imageUrl,
      };

  factory Category.fromJson(String id, Map<String, dynamic> json) => Category(
        id: id,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
      );

  factory Category.fromFirestore(DocumentSnapshot doc) =>
      Category.fromJson(doc.id, doc.data() as Map<String, dynamic>);
}

class CartItem {
  final Product product;
  final String selectedSize;
  final String selectedColor;
  int quantity;

  CartItem({
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
    this.quantity = 1,
  });
}
