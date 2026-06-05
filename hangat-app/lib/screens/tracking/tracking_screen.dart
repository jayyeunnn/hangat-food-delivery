import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/order.dart';
import '../../providers/orders_provider.dart';
import '../../utils/formatters.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  Timer? _timer;

  // Urutan progres untuk simulasi (portfolio: status jalan otomatis).
  static const _flow = [
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.pickedUp,
    OrderStatus.delivered,
  ];

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  void _startSimulation() {
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      final order = ref.read(ordersProvider.notifier).byId(widget.orderId);
      if (order == null) return;
      final idx = _flow.indexOf(order.status);
      if (idx >= 0 && idx < _flow.length - 1) {
        ref.read(ordersProvider.notifier).updateStatus(widget.orderId, _flow[idx + 1]);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(ordersProvider.select(
        (orders) => orders.where((o) => o.id == widget.orderId).firstOrNull));

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(
        title: const Text('Lacak Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: order == null
          ? Center(child: Text('Pesanan tidak ditemukan', style: HangatTextStyles.bodyMdMuted))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildStatusHeader(order),
                const SizedBox(height: 24),
                _buildStepper(order.status),
                const SizedBox(height: 24),
                if (order.status == OrderStatus.pickedUp || order.status == OrderStatus.delivered)
                  _buildDriverCard(),
                const SizedBox(height: 12),
                _buildOrderSummary(order),
                const SizedBox(height: 20),
                if (order.status == OrderStatus.delivered)
                  ElevatedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text('Pesanan Diterima'),
                  ),
              ],
            ),
    );
  }

  Widget _buildStatusHeader(Order order) {
    final delivered = order.status == OrderStatus.delivered;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: delivered
              ? [HangatColors.success, const Color(0xFF15803D)]
              : [HangatColors.primary, HangatColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: Colors.white.withAlpha(45), borderRadius: BorderRadius.circular(14)),
            child: Icon(
              delivered ? Icons.check_rounded : Icons.delivery_dining_rounded,
              color: Colors.white, size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.status.label, style: HangatTextStyles.titleMd.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  delivered ? 'Selamat menikmati selagi hangat!' : 'Estimasi tiba 20-30 menit',
                  style: HangatTextStyles.caption.copyWith(color: Colors.white.withAlpha(220)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper(OrderStatus status) {
    const steps = [
      (OrderStatus.confirmed, 'Dikonfirmasi', Icons.receipt_long_rounded),
      (OrderStatus.preparing, 'Dipersiapkan', Icons.soup_kitchen_rounded),
      (OrderStatus.pickedUp, 'Dijemput', Icons.delivery_dining_rounded),
      (OrderStatus.delivered, 'Tiba', Icons.home_rounded),
    ];
    final currentIdx = _flow.indexOf(status);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HangatColors.border),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Garis penghubung
            final stepIdx = i ~/ 2;
            final done = stepIdx < currentIdx;
            return Expanded(
              child: Container(height: 2, color: done ? HangatColors.success : HangatColors.border),
            );
          }
          final stepIdx = i ~/ 2;
          final (_, label, icon) = steps[stepIdx];
          final done = stepIdx < currentIdx;
          final active = stepIdx == currentIdx;
          final color = done ? HangatColors.success : (active ? HangatColors.primary : HangatColors.border);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: done || active ? color : HangatColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  done ? Icons.check_rounded : icon,
                  size: 18,
                  color: done || active ? Colors.white : HangatColors.border,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  style: HangatTextStyles.caption.copyWith(
                    fontSize: 10,
                    color: done || active ? HangatColors.text : HangatColors.textMuted,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDriverCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HangatColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: HangatColors.primarySoft, borderRadius: BorderRadius.circular(24)),
            child: const Icon(Icons.person_rounded, color: HangatColors.primary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Budi Hartono', style: HangatTextStyles.label),
                Text('Honda Beat · BP 1234 Xy', style: HangatTextStyles.caption),
              ],
            ),
          ),
          _circleBtn(Icons.phone_rounded, HangatColors.success),
          const SizedBox(width: 8),
          _circleBtn(Icons.chat_bubble_rounded, HangatColors.primary),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, Color color) => Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color, size: 20),
      );

  Widget _buildOrderSummary(Order order) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.restaurantName, style: HangatTextStyles.label),
              Text('#${order.id}', style: HangatTextStyles.caption),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
          ...order.items.map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Text('${i.quantity}x', style: HangatTextStyles.caption.copyWith(color: HangatColors.primary)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(i.menuItem.name, style: HangatTextStyles.bodyMd)),
                    Text(Formatters.currency(i.subtotal), style: HangatTextStyles.caption),
                  ],
                ),
              )),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total · ${order.paymentMethod}', style: HangatTextStyles.label),
              Text(Formatters.currency(order.total), style: HangatTextStyles.titleMd.copyWith(color: HangatColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: HangatColors.textMuted),
              const SizedBox(width: 4),
              Expanded(child: Text('${order.addressLabel} · ${order.addressDetail}',
                  style: HangatTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ],
      ),
    );
  }
}
