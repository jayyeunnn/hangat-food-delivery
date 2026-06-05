import 'cart_item.dart';

enum OrderStatus { pending, confirmed, preparing, pickedUp, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => 'Menunggu',
        OrderStatus.confirmed => 'Dikonfirmasi',
        OrderStatus.preparing => 'Dipersiapkan',
        OrderStatus.pickedUp => 'Dijemput Driver',
        OrderStatus.delivered => 'Tiba',
        OrderStatus.cancelled => 'Dibatalkan',
      };

  /// Key string untuk lookup warna di HangatColors.statusColor.
  String get key => switch (this) {
        OrderStatus.pending => 'PENDING',
        OrderStatus.confirmed => 'CONFIRMED',
        OrderStatus.preparing => 'PREPARING',
        OrderStatus.pickedUp => 'PICKED_UP',
        OrderStatus.delivered => 'DELIVERED',
        OrderStatus.cancelled => 'CANCELLED',
      };

  bool get isOngoing =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;
}

class Order {
  const Order({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantImageUrl,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.addressLabel,
    required this.addressDetail,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.promoCode,
  });

  final String id;
  final String restaurantId;
  final String restaurantName;
  final String? restaurantImageUrl;
  final List<CartItem> items;
  final int subtotal;
  final int deliveryFee;
  final int discount;
  final int total;
  final String addressLabel;
  final String addressDetail;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final String? promoCode;

  int get totalItems => items.fold(0, (s, i) => s + i.quantity);

  Order copyWith({OrderStatus? status}) => Order(
        id: id,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        restaurantImageUrl: restaurantImageUrl,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        discount: discount,
        total: total,
        addressLabel: addressLabel,
        addressDetail: addressDetail,
        paymentMethod: paymentMethod,
        status: status ?? this.status,
        createdAt: createdAt,
        promoCode: promoCode,
      );
}
