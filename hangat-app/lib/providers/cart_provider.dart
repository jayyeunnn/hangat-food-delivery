import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';

/// State keranjang. MVP: single-restaurant cart (multi-merchant out of scope).
class CartState {
  const CartState({
    this.restaurantId,
    this.restaurantName,
    this.deliveryFee = 0,
    this.items = const [],
  });

  final String? restaurantId;
  final String? restaurantName;
  final int deliveryFee;
  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, i) => sum + i.quantity);
  int get subtotal => items.fold(0, (sum, i) => sum + i.subtotal);
  int get total => subtotal + (items.isEmpty ? 0 : deliveryFee);
  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    String? restaurantId,
    String? restaurantName,
    int? deliveryFee,
    List<CartItem>? items,
  }) =>
      CartState(
        restaurantId: restaurantId ?? this.restaurantId,
        restaurantName: restaurantName ?? this.restaurantName,
        deliveryFee: deliveryFee ?? this.deliveryFee,
        items: items ?? this.items,
      );
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  /// True jika menambah item dari restoran berbeda (perlu konfirmasi reset).
  bool isDifferentRestaurant(String restaurantId) =>
      state.items.isNotEmpty && state.restaurantId != restaurantId;

  /// Tambah item. Jika dari restoran berbeda, keranjang di-reset dulu.
  void addItem(Restaurant restaurant, MenuItem item, {int quantity = 1, String? notes}) {
    if (state.restaurantId != null && state.restaurantId != restaurant.id) {
      // Reset untuk restoran baru
      state = CartState(
        restaurantId: restaurant.id,
        restaurantName: restaurant.name,
        deliveryFee: restaurant.deliveryFee ?? 0,
        items: [CartItem(menuItem: item, quantity: quantity, notes: notes)],
      );
      return;
    }

    final existingIndex = state.items.indexWhere((c) => c.menuItem.id == item.id);
    final newItems = [...state.items];
    if (existingIndex >= 0) {
      final existing = newItems[existingIndex];
      newItems[existingIndex] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      newItems.add(CartItem(menuItem: item, quantity: quantity, notes: notes));
    }
    state = state.copyWith(
      restaurantId: restaurant.id,
      restaurantName: restaurant.name,
      deliveryFee: restaurant.deliveryFee ?? 0,
      items: newItems,
    );
  }

  void increment(String menuItemId) {
    final items = state.items
        .map((c) => c.menuItem.id == menuItemId ? c.copyWith(quantity: c.quantity + 1) : c)
        .toList();
    state = state.copyWith(items: items);
  }

  void decrement(String menuItemId) {
    final items = <CartItem>[];
    for (final c in state.items) {
      if (c.menuItem.id == menuItemId) {
        if (c.quantity > 1) {
          items.add(c.copyWith(quantity: c.quantity - 1));
        }
        // qty == 1 → item dihapus (tidak ditambahkan)
      } else {
        items.add(c);
      }
    }
    if (items.isEmpty) {
      state = const CartState();
    } else {
      state = state.copyWith(items: items);
    }
  }

  void removeItem(String menuItemId) {
    final items = state.items.where((c) => c.menuItem.id != menuItemId).toList();
    state = items.isEmpty ? const CartState() : state.copyWith(items: items);
  }

  /// Jumlah item tertentu di keranjang (untuk badge di menu tile).
  int quantityOf(String menuItemId) {
    final match = state.items.where((c) => c.menuItem.id == menuItemId);
    return match.isEmpty ? 0 : match.first.quantity;
  }

  void clear() => state = const CartState();

  /// Isi ulang keranjang dari order lama (fitur "Pesan Lagi").
  void reorder({
    required String restaurantId,
    required String restaurantName,
    required int deliveryFee,
    required List<CartItem> items,
  }) {
    state = CartState(
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      deliveryFee: deliveryFee,
      items: items,
    );
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) => CartNotifier());

/// Jumlah total item — untuk badge di bottom nav.
final cartCountProvider = Provider<int>((ref) => ref.watch(cartProvider).totalItems);
