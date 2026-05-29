import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  AddressModel? _selectedAddress;
  PaymentCardModel? _selectedCard;
  bool _isPlacingOrder = false;

  Future<void> _placeOrder(CartProvider cart) async {
    if (_selectedAddress == null) {
      _showError('Please select a shipping address.');
      return;
    }
    if (_selectedCard == null) {
      _showError('Please select a payment method.');
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final items = cart.items
          .map((ci) => OrderItem(
                productId: ci.product.id,
                productName: ci.product.name,
                imageUrl: ci.product.imageUrl,
                price: ci.product.price,
                quantity: ci.quantity,
                selectedSize: ci.selectedSize,
                selectedColor: ci.selectedColor,
              ))
          .toList();

      final order = OrderModel(
        id: '',
        userId: uid,
        items: items,
        shippingAddress: _selectedAddress!.toJson()..['id'] = _selectedAddress!.id,
        subtotal: cart.subtotal,
        shipping: cart.shipping,
        total: cart.total,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      final orderId = await FirestoreService.placeOrder(order);
      cart.clear();

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Order Placed!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order #${orderId.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your order has been placed successfully and is being processed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (r) => false);
                },
                child: const Text('Continue Shopping'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/orders', (r) => r.settings.name == '/home');
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                child: const Text('View Orders',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      _showError('Failed to place order: $e');
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Checkout'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Shipping Address ──────────────────────────────────────────
            _sectionTitle('Shipping Address'),
            const SizedBox(height: 10),
            StreamBuilder<List<AddressModel>>(
              stream: FirestoreService.addressesStream(),
              builder: (context, snap) {
                final addresses = snap.data ?? [];
                if (addresses.isEmpty) {
                  return _emptyCard(
                    icon: Icons.location_on_outlined,
                    message: 'No saved addresses.',
                    action: 'Add Address',
                    onTap: () => Navigator.pushNamed(context, '/addresses'),
                  );
                }
                return Column(
                  children: addresses.map((addr) {
                    final selected = _selectedAddress?.id == addr.id;
                    return _selectableCard(
                      selected: selected,
                      onTap: () => setState(() => _selectedAddress = addr),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  addr.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (addr.isDefault) ...[
                                const SizedBox(width: 8),
                                const Text('Default',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.green)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(addr.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(addr.oneLiner,
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13)),
                          Text(addr.country,
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/addresses'),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Manage Addresses'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ),
            const SizedBox(height: 8),

            // ── Payment Method ────────────────────────────────────────────
            _sectionTitle('Payment Method'),
            const SizedBox(height: 10),
            StreamBuilder<List<PaymentCardModel>>(
              stream: FirestoreService.paymentCardsStream(),
              builder: (context, snap) {
                final cards = snap.data ?? [];
                if (cards.isEmpty) {
                  return _emptyCard(
                    icon: Icons.credit_card_outlined,
                    message: 'No saved payment cards.',
                    action: 'Add Card',
                    onTap: () =>
                        Navigator.pushNamed(context, '/payment_methods'),
                  );
                }
                return Column(
                  children: cards.map((card) {
                    final selected = _selectedCard?.id == card.id;
                    return _selectableCard(
                      selected: selected,
                      onTap: () => setState(() => _selectedCard = card),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.credit_card,
                                color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(card.cardholderName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(
                                '${card.cardType}  ${card.maskedNumber}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13),
                              ),
                              Text('Exp: ${card.expiryDate}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, '/payment_methods'),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Manage Cards'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ),
            const SizedBox(height: 8),

            // ── Order Summary ─────────────────────────────────────────────
            _sectionTitle('Order Summary'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  ...cart.items.map((ci) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${ci.product.name} ×${ci.quantity}',
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '\$${(ci.product.price * ci.quantity).toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      )),
                  const Divider(),
                  _summaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 6),
                  _summaryRow('Shipping', '\$${cart.shipping.toStringAsFixed(2)}'),
                  const Divider(),
                  _summaryRow(
                    'Total',
                    '\$${cart.total.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            CustomButton(
              text: 'Place Order',
              isLoading: _isPlacingOrder,
              onPressed: () => _placeOrder(cart),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      );

  Widget _summaryRow(String label, String value, {bool bold = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
              color: bold ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
              color: bold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      );

  Widget _selectableCard({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey,
                  width: 2,
                ),
                color: selected ? AppColors.primary : Colors.transparent,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String message,
    required String action,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Text(message,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onTap,
            child: Text(action,
                style: const TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
