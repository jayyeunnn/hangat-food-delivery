import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/menu_item.dart';
import '../../models/restaurant.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/restaurant/menu_item_sheet.dart';

class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(restaurantDetailProvider(restaurantId));

    return Scaffold(
      backgroundColor: HangatColors.background,
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: HangatColors.primary)),
        error: (err, _) => SafeArea(
          child: Center(
            child: ErrorState(
              message: err.toString(),
              onRetry: () => ref.invalidate(restaurantDetailProvider(restaurantId)),
            ),
          ),
        ),
        data: (r) => CustomScrollView(
          slivers: [
            // App bar dengan foto resto
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: HangatColors.surface,
              foregroundColor: HangatColors.text,
              automaticallyImplyLeading: false,
              leadingWidth: 60,
              leading: Padding(
                padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: HangatColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: HangatColors.primary.withAlpha(90),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: r.imageUrl != null
                    ? CachedNetworkImage(imageUrl: r.imageUrl!, fit: BoxFit.cover)
                    : Container(
                        color: HangatColors.primarySoft,
                        child: const Icon(Icons.storefront_rounded, size: 80, color: HangatColors.primary),
                      ),
              ),
            ),

            // Info resto
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(r.name, style: HangatTextStyles.h2)),
                        if (!r.isOpen)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: HangatColors.danger.withAlpha(20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text('Tutup', style: HangatTextStyles.caption.copyWith(
                              color: HangatColors.danger, fontWeight: FontWeight.w700)),
                          ),
                      ],
                    ),
                    if (r.categoryLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(r.categoryLabel, style: HangatTextStyles.bodyMdMuted),
                    ],
                    if (r.description != null) ...[
                      const SizedBox(height: 8),
                      Text(r.description!, style: HangatTextStyles.bodyMd),
                    ],
                    const SizedBox(height: 16),
                    // Meta chips
                    Row(
                      children: [
                        _metaChip(Icons.star_rounded, '${r.rating.toStringAsFixed(1)} (${r.totalReviews})', HangatColors.accent),
                        const SizedBox(width: 8),
                        if (r.distanceKm != null)
                          _metaChip(Icons.location_on_outlined, '${r.distanceKm!.toStringAsFixed(1)} km', HangatColors.textMuted),
                        const SizedBox(width: 8),
                        if (r.deliveryFee != null)
                          _metaChip(
                            Icons.delivery_dining_outlined,
                            r.deliveryFee == 0 ? 'Gratis' : Formatters.currency(r.deliveryFee!),
                            r.deliveryFee == 0 ? HangatColors.success : HangatColors.textMuted,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text('Menu', style: HangatTextStyles.titleMd),
                  ],
                ),
              ),
            ),

            // Menu list
            _MenuSection(restaurant: r),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      bottomNavigationBar: const _CartBottomBar(),
    );
  }

  Widget _metaChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HangatColors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: HangatTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Section menu — load terpisah agar bisa punya loading state sendiri.
class _MenuSection extends ConsumerWidget {
  const _MenuSection({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(restaurantMenuProvider(restaurant.id));

    return menuAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator(color: HangatColors.primary)),
        ),
      ),
      error: (err, _) => SliverToBoxAdapter(
        child: ErrorState(
          message: err.toString(),
          compact: true,
          onRetry: () => ref.invalidate(restaurantMenuProvider(restaurant.id)),
        ),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Center(child: Text('Belum ada menu', style: HangatTextStyles.bodyMdMuted)),
            ),
          );
        }
        return SliverList.builder(
          itemCount: categories.length,
          itemBuilder: (_, ci) {
            final cat = categories[ci];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Text(cat.name, style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
                ),
                ...cat.items.map((item) => _MenuItemTile(restaurant: restaurant, item: item)),
              ],
            );
          },
        );
      },
    );
  }
}

class _MenuItemTile extends ConsumerWidget {
  const _MenuItemTile({required this.restaurant, required this.item});
  final Restaurant restaurant;
  final MenuItem item;

  void _add(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    HapticFeedback.selectionClick();
    if (cart.isDifferentRestaurant(restaurant.id)) {
      _confirmReplace(context, ref);
      return;
    }
    cart.addItem(restaurant, item);
  }

  void _confirmReplace(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: HangatColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Ganti keranjang?', style: HangatTextStyles.titleMd),
        content: Text(
          'Keranjangmu berisi item dari restoran lain. Mau ganti dengan pesanan dari ${restaurant.name}?',
          style: HangatTextStyles.bodyMdMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).addItem(restaurant, item);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
            child: const Text('Ganti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = item.isAvailable;
    final qty = ref.watch(cartProvider.select((c) =>
        c.items.where((i) => i.menuItem.id == item.id).fold(0, (s, i) => s + i.quantity)));

    return Opacity(
      opacity: available ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: () => showMenuItemSheet(context, restaurant: restaurant, item: item),
        behavior: HitTestBehavior.opaque,
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 80,
                height: 80,
                child: item.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: HangatColors.primarySoft),
                        errorWidget: (_, __, ___) => Container(
                          color: HangatColors.primarySoft,
                          child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 28),
                        ),
                      )
                    : Container(
                        color: HangatColors.primarySoft,
                        child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 28),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: HangatTextStyles.label),
                  if (item.description != null) ...[
                    const SizedBox(height: 2),
                    Text(item.description!, style: HangatTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    available ? Formatters.currency(item.price) : 'Habis',
                    style: HangatTextStyles.label.copyWith(
                      color: available ? HangatColors.primary : HangatColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Kontrol qty: "+" saat 0, stepper saat > 0
            if (available)
              qty == 0
                  ? GestureDetector(
                      onTap: () => _add(context, ref),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: HangatColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: HangatColors.primary.withAlpha(70), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                      ),
                    )
                  : _QtyStepper(
                      qty: qty,
                      onDecrement: () {
                        HapticFeedback.selectionClick();
                        ref.read(cartProvider.notifier).decrement(item.id);
                      },
                      onIncrement: () {
                        HapticFeedback.selectionClick();
                        ref.read(cartProvider.notifier).increment(item.id);
                      },
                    ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Bar bawah yang muncul saat keranjang terisi — jumlah item + subtotal + CTA.
class _CartBottomBar extends ConsumerWidget {
  const _CartBottomBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () => context.go('/cart'),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: HangatColors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: HangatColors.primary.withAlpha(90), blurRadius: 14, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                // Badge jumlah item
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${cart.totalItems}',
                    style: HangatTextStyles.label.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Text('Lihat Keranjang', style: HangatTextStyles.label.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  Formatters.currency(cart.subtotal),
                  style: HangatTextStyles.titleMd.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stepper qty [-  N  +] untuk item yang sudah ada di keranjang.
class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.qty, required this.onDecrement, required this.onIncrement});

  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: HangatColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: HangatColors.primary.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(Icons.remove_rounded, onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$qty',
              style: HangatTextStyles.label.copyWith(color: HangatColors.primaryDark, fontWeight: FontWeight.w700),
            ),
          ),
          _btn(Icons.add_rounded, onIncrement),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 32,
          height: 36,
          child: Icon(icon, size: 18, color: HangatColors.primary),
        ),
      );
}
