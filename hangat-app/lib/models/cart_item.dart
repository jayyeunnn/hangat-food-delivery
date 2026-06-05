import 'menu_item.dart';

class CartItem {
  const CartItem({required this.menuItem, required this.quantity, this.notes});

  final MenuItem menuItem;
  final int quantity;
  final String? notes;

  int get subtotal => menuItem.price * quantity;

  CartItem copyWith({int? quantity, String? notes}) => CartItem(
        menuItem: menuItem,
        quantity: quantity ?? this.quantity,
        notes: notes ?? this.notes,
      );
}
