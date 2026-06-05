import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order.dart';

/// Store order in-memory (mode portofolio). Order yang dibuat di checkout
/// tersimpan di sini agar bisa tampil di History & Tracking.
class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super(const []);

  void addOrder(Order order) {
    state = [order, ...state];
  }

  Order? byId(String id) {
    final match = state.where((o) => o.id == id);
    return match.isEmpty ? null : match.first;
  }

  void updateStatus(String id, OrderStatus status) {
    state = [
      for (final o in state) o.id == id ? o.copyWith(status: status) : o,
    ];
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>(
  (ref) => OrdersNotifier(),
);

/// Order yang sedang berjalan (belum delivered/cancelled).
final ongoingOrdersProvider = Provider<List<Order>>((ref) {
  return ref.watch(ordersProvider).where((o) => o.status.isOngoing).toList();
});

/// Order yang sudah selesai / dibatalkan.
final pastOrdersProvider = Provider<List<Order>>((ref) {
  return ref.watch(ordersProvider).where((o) => !o.status.isOngoing).toList();
});
