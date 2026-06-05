import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../utils/formatters.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(
        title: const Text('Keranjang'),
        automaticallyImplyLeading: false,
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              child: Text('Kosongkan', style: HangatTextStyles.label.copyWith(color: HangatColors.danger)),
            ),
        ],
      ),
      body: cart.isEmpty ? _buildEmpty(context) : _buildCart(context, ref, cart),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmpty(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(color: HangatColors.primarySoft, borderRadius: BorderRadius.circular(40)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 28,
                    child: Icon(Icons.shopping_bag_rounded, size: 72, color: HangatColors.primary.withAlpha(40)),
                  ),
                  const Icon(Icons.add_shopping_cart_rounded, size: 56, color: HangatColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text('Keranjangmu masih kosong', style: HangatTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Yuk, tambahkan makanan dari warung favoritmu. Semua pilihan ada di sini.',
              style: HangatTextStyles.bodyMdMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.storefront_rounded, size: 18),
              label: const Text('Lihat Restoran Terdekat'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Cart terisi ──────────────────────────────────────────────────────────
  Widget _buildCart(BuildContext context, WidgetRef ref, CartState cart) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              // Header restoran
              Row(
                children: [
                  const Icon(Icons.storefront_rounded, size: 18, color: HangatColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(cart.restaurantName ?? '', style: HangatTextStyles.titleMd)),
                ],
              ),
              const SizedBox(height: 16),
              // Item list
              ...cart.items.map((item) => _CartItemTile(item: item)),
              const SizedBox(height: 8),
              // Ringkasan
              _buildSummary(cart),
            ],
          ),
        ),
        // CTA checkout
        _buildCheckoutBar(context, cart),
      ],
    );
  }

  Widget _buildSummary(CartState cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HangatColors.border),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', Formatters.currency(cart.subtotal)),
          const SizedBox(height: 8),
          _summaryRow('Ongkir', cart.deliveryFee == 0 ? 'Gratis' : Formatters.currency(cart.deliveryFee)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          _summaryRow('Total', Formatters.currency(cart.total), bold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: bold ? HangatTextStyles.titleMd : HangatTextStyles.bodyMdMuted),
        Text(
          value,
          style: bold
              ? HangatTextStyles.titleMd.copyWith(color: HangatColors.primary)
              : HangatTextStyles.bodyMd,
        ),
      ],
    );
  }

  Widget _buildCheckoutBar(BuildContext context, CartState cart) {
    return Container(
      decoration: BoxDecoration(
        color: HangatColors.surface,
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () => context.push('/checkout'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lanjut ke Pembayaran', style: HangatTextStyles.label.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Text('· ${Formatters.currency(cart.total)}', style: HangatTextStyles.label.copyWith(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  const _CartItemTile({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = item.menuItem;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 64,
              height: 64,
              child: menu.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: menu.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: HangatColors.primarySoft),
                      errorWidget: (_, __, ___) => Container(
                        color: HangatColors.primarySoft,
                        child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 24),
                      ),
                    )
                  : Container(
                      color: HangatColors.primarySoft,
                      child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 24),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu.name, style: HangatTextStyles.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(Formatters.currency(menu.price), style: HangatTextStyles.caption),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Formatters.currency(item.subtotal),
                      style: HangatTextStyles.label.copyWith(color: HangatColors.primary, fontWeight: FontWeight.w700),
                    ),
                    _MiniStepper(
                      qty: item.quantity,
                      onDecrement: () {
                        HapticFeedback.selectionClick();
                        ref.read(cartProvider.notifier).decrement(menu.id);
                      },
                      onIncrement: () {
                        HapticFeedback.selectionClick();
                        ref.read(cartProvider.notifier).increment(menu.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper({required this.qty, required this.onDecrement, required this.onIncrement});
  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: HangatColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: HangatColors.primary.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(qty > 1 ? Icons.remove_rounded : Icons.delete_outline_rounded, onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('$qty', style: HangatTextStyles.label.copyWith(color: HangatColors.primaryDark, fontWeight: FontWeight.w700)),
          ),
          _btn(Icons.add_rounded, onIncrement),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: 30, height: 32, child: Icon(icon, size: 16, color: HangatColors.primary)),
      );
}
