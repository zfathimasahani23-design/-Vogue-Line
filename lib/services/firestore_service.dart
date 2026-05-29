import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── PRODUCTS ────────────────────────────────────────────────────────────────

  static Stream<List<Product>> productsStream() {
    return _db.collection('products').snapshots().map(
          (snap) => snap.docs.map(Product.fromFirestore).toList(),
        );
  }

  static Stream<List<Product>> productsByCategoryStream(String category) {
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snap) => snap.docs.map(Product.fromFirestore).toList());
  }

  static Future<Product?> getProductById(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (doc.exists) return Product.fromFirestore(doc);
    return null;
  }

  // ─── CATEGORIES ──────────────────────────────────────────────────────────────

  static Stream<List<Category>> categoriesStream() {
    return _db.collection('categories').snapshots().map(
          (snap) => snap.docs.map(Category.fromFirestore).toList(),
        );
  }

  // ─── USER PROFILE ─────────────────────────────────────────────────────────

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static Future<UserModel?> getUserProfile() async {
    if (_uid == null) return null;
    final doc = await _db.collection('users').doc(_uid).get();
    if (doc.exists) return UserModel.fromJson(_uid!, doc.data()!);
    return null;
  }

  static Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).update(data);
  }

  // ─── ADDRESSES ────────────────────────────────────────────────────────────

  static Stream<List<AddressModel>> addressesStream() {
    if (_uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AddressModel.fromJson(d.id, d.data()))
            .toList());
  }

  static Future<void> addAddress(AddressModel address) async {
    if (_uid == null) return;
    final ref =
        _db.collection('users').doc(_uid).collection('addresses');
    // If first address or isDefault, reset others
    if (address.isDefault) await _resetDefaultAddresses();
    await ref.add(address.toJson());
  }

  static Future<void> updateAddress(AddressModel address) async {
    if (_uid == null) return;
    if (address.isDefault) await _resetDefaultAddresses();
    await _db
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .doc(address.id)
        .update(address.toJson());
  }

  static Future<void> deleteAddress(String addressId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  static Future<void> _resetDefaultAddresses() async {
    if (_uid == null) return;
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .where('isDefault', isEqualTo: true)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.update({'isDefault': false});
    }
  }

  // ─── PAYMENT CARDS ────────────────────────────────────────────────────────

  static Stream<List<PaymentCardModel>> paymentCardsStream() {
    if (_uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('paymentCards')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => PaymentCardModel.fromJson(d.id, d.data()))
            .toList());
  }

  static Future<void> addPaymentCard(PaymentCardModel card) async {
    if (_uid == null) return;
    if (card.isDefault) await _resetDefaultCards();
    await _db
        .collection('users')
        .doc(_uid)
        .collection('paymentCards')
        .add(card.toJson());
  }

  static Future<void> updatePaymentCard(PaymentCardModel card) async {
    if (_uid == null) return;
    if (card.isDefault) await _resetDefaultCards();
    await _db
        .collection('users')
        .doc(_uid)
        .collection('paymentCards')
        .doc(card.id)
        .update(card.toJson());
  }

  static Future<void> deletePaymentCard(String cardId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('paymentCards')
        .doc(cardId)
        .delete();
  }

  static Future<void> _resetDefaultCards() async {
    if (_uid == null) return;
    final snap = await _db
        .collection('users')
        .doc(_uid)
        .collection('paymentCards')
        .where('isDefault', isEqualTo: true)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.update({'isDefault': false});
    }
  }

  // ─── ORDERS ───────────────────────────────────────────────────────────────

  static Future<String> placeOrder(OrderModel order) async {
    final ref = await _db.collection('orders').add(order.toJson());
    return ref.id;
  }

  static Stream<List<OrderModel>> orderHistoryStream() {
    if (_uid == null) return const Stream.empty();
    return _db
        .collection('orders')
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snap) {
          final orders = snap.docs.map(OrderModel.fromFirestore).toList();
          orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return orders;
        });
  }
}
