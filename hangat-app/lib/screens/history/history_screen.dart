import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/order.dart';
import '../../providers/orders_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/common/review_sheet.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ongoing = ref.watch(ongoingOrdersProvider);
    final past = ref.watch(pastOrdersProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: HangatColors.background,
        appBar: AppBar(
          title: const Text('Pesanan Saya'),
          automaticallyImplyLeading: false,
          bottom: TabBar(
            labelStyle: HangatTextStyles.label,
            unselectedLabelStyle: HangatTextStyles.labelMuted,
            indicatorColor: HangatColors.primary,
            indicatorWeight: 3,
            labelColor: HangatColors.primary,
            unselectedLabelColor: HangatColors.textMuted,
            dividerColor: HangatColors.border,
            tabs: const [Tab(text: 'Berlangsung'), Tab(text: 'Selesai')],
          ),
        ),
        body: TabBarView(
          children: [
            ongoing.isEmpty
                ? _buildOngoingEmpty(context)
                : _buildList(context, ongoing),
            past.isEmpty
                ? _buildDoneEmpty(context)
                : _buildList(context, past),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Order> orders) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
    );
  }

  Widget _buildOngoingEmpty(BuildContext context) => _EmptyState(
        bgColor: const Color(0xFFE0F2FE),
        iconBg: Icons.delivery_dining_rounded,
        iconBgColor: HangatColors.info,
        iconFront: Icons.receipt_long_rounded,
        title: 'Tidak ada pesanan aktif',
        subtitle: 'Pesanan yang sedang diproses akan muncul di sini. Kamu bisa pantau status pesanan secara real-time.',
        ctaLabel: 'Buat Pesanan Baru',
        ctaIcon: Icons.add_shopping_cart_rounded,
        onCta: () => context.go('/home'),
      );

  Widget _buildDoneEmpty(BuildContext context) => _EmptyState(
        bgColor: HangatColors.primarySoft,
        iconBg: Icons.local_fire_department_rounded,
        iconBgColor: HangatColors.primary,
        iconFront: Icons.check_circle_outline_rounded,
        title: 'Belum ada riwayat pesanan',
        subtitle: 'Setiap pesanan yang selesai akan tersimpan di sini. Re-order favoritmu hanya dengan satu ketukan.',
        ctaLabel: 'Mulai Pesan Sekarang',
        ctaIcon: Icons.storefront_rounded,
        onCta: () => context.go('/home'),
      );
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order});
  final Order order;

  void _reorder(BuildContext context, WidgetRef ref) {
    ref.read(cartProvider.notifier).reorder(
          restaurantId: order.restaurantId,
          restaurantName: order.restaurantName,
          deliveryFee: order.deliveryFee,
          items: order.items,
        );
    context.go('/cart');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${order.totalItems} item ditambahkan ke keranjang'),
        backgroundColor: HangatColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewed = ref.watch(reviewsProvider.select((m) => m[order.id]));
    final isDelivered = order.status == OrderStatus.delivered;
    final showActions = !order.status.isOngoing; // delivered atau cancelled

    return GestureDetector(
      onTap: () => context.push('/tracking/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HangatColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HangatColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(order.restaurantName, style: HangatTextStyles.label)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: HangatColors.statusBgColor(order.status.key),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    order.status.label,
                    style: HangatTextStyles.caption.copyWith(
                      color: HangatColors.statusColor(order.status.key),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${order.totalItems} item · ${Formatters.dateTime(order.createdAt)}',
              style: HangatTextStyles.caption,
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(Formatters.currency(order.total),
                    style: HangatTextStyles.label.copyWith(color: HangatColors.primary, fontWeight: FontWeight.w700)),
                if (order.status.isOngoing)
                  Row(
                    children: [
                      Text('Lacak', style: HangatTextStyles.caption.copyWith(color: HangatColors.primary, fontWeight: FontWeight.w600)),
                      const Icon(Icons.chevron_right_rounded, size: 16, color: HangatColors.primary),
                    ],
                  ),
              ],
            ),

            // Action row untuk order selesai/dibatalkan
            if (showActions) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reorder(context, ref),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Pesan Lagi'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                    ),
                  ),
                  if (isDelivered) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: reviewed != null
                          ? Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: HangatColors.accent.withAlpha(25),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.star_rounded, size: 16, color: HangatColors.accent),
                                  const SizedBox(width: 4),
                                  Text('${reviewed.rating}/5 · Diulas',
                                      style: HangatTextStyles.caption.copyWith(
                                          color: HangatColors.accent, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            )
                          : ElevatedButton.icon(
                              onPressed: () => showReviewSheet(context,
                                  orderId: order.id, restaurantName: order.restaurantName),
                              icon: const Icon(Icons.star_outline_rounded, size: 16),
                              label: const Text('Beri Ulasan'),
                              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 42)),
                            ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.bgColor,
    required this.iconBg,
    required this.iconBgColor,
    required this.iconFront,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.ctaIcon,
    required this.onCta,
  });

  final Color bgColor;
  final IconData iconBg;
  final Color iconBgColor;
  final IconData iconFront;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final IconData ctaIcon;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160, height: 160,
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(40)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(bottom: 24, child: Icon(iconBg, size: 72, color: iconBgColor.withAlpha(40))),
                  Icon(iconFront, size: 56, color: iconBgColor),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(title, style: HangatTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(subtitle, style: HangatTextStyles.bodyMdMuted, textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onCta,
              icon: Icon(ctaIcon, size: 18),
              label: Text(ctaLabel),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }
}
