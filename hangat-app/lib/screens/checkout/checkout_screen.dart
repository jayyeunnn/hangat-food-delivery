import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/address.dart';
import '../../models/order.dart';
import '../../models/promo_result.dart';
import '../../providers/api_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/address_provider.dart';
import '../../providers/orders_provider.dart';
import '../../utils/formatters.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _promoCtrl = TextEditingController();
  PromoResult? _promo;
  bool _checkingPromo = false;
  String? _promoError;
  String _paymentMethod = 'COD';
  bool _placing = false;

  static const _payments = [
    ('COD', 'Bayar di Tempat (COD)', Icons.payments_outlined),
    ('QRIS', 'QRIS', Icons.qr_code_2_rounded),
    ('TRANSFER', 'Transfer Bank', Icons.account_balance_outlined),
  ];

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  int get _subtotal => ref.read(cartProvider).subtotal;
  int get _baseDelivery => ref.read(cartProvider).deliveryFee;

  int get _effectiveDelivery =>
      _promo?.deliveryFeeOverride ?? _baseDelivery;
  int get _discount => _promo?.discount ?? 0;
  int get _total => _subtotal + _effectiveDelivery - _discount;

  Future<void> _applyPromo() async {
    final code = _promoCtrl.text.trim();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _checkingPromo = true;
      _promoError = null;
    });
    final result = await ref.read(apiServiceProvider).validatePromo(code, _subtotal, _baseDelivery);
    if (!mounted) return;
    setState(() {
      _checkingPromo = false;
      if (result.valid) {
        _promo = result;
        _promoError = null;
      } else {
        _promo = null;
        _promoError = result.message;
      }
    });
  }

  void _removePromo() {
    setState(() {
      _promo = null;
      _promoCtrl.clear();
      _promoError = null;
    });
  }

  Future<void> _placeOrder(Address address) async {
    final cart = ref.read(cartProvider);
    setState(() => _placing = true);
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 900)); // simulasi proses

    final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    final order = Order(
      id: orderId,
      restaurantId: cart.restaurantId ?? '',
      restaurantName: cart.restaurantName ?? '',
      items: cart.items,
      subtotal: _subtotal,
      deliveryFee: _effectiveDelivery,
      discount: _discount,
      total: _total,
      addressLabel: address.label,
      addressDetail: address.address,
      paymentMethod: _paymentMethod,
      status: OrderStatus.confirmed,
      createdAt: DateTime.now(),
      promoCode: _promo?.code,
    );

    ref.read(ordersProvider.notifier).addOrder(order);
    ref.read(cartProvider.notifier).clear();

    if (!mounted) return;
    context.go('/tracking/$orderId');
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final addresses = ref.watch(addressesProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);

    if (cart.isEmpty) {
      // Cart kosong (mis. setelah order) — kembali ke home
      return Scaffold(
        backgroundColor: HangatColors.background,
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(child: Text('Keranjang kosong', style: HangatTextStyles.bodyMdMuted)),
      );
    }

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(title: const Text('Konfirmasi Pesanan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Alamat
          _sectionTitle('Alamat Pengiriman'),
          const SizedBox(height: 8),
          _addressCard(context, selectedAddress, addresses),
          const SizedBox(height: 20),

          // Ringkasan item
          _sectionTitle('Pesananmu'),
          const SizedBox(height: 8),
          _CardShell(
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.storefront_rounded, size: 16, color: HangatColors.primary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(cart.restaurantName ?? '', style: HangatTextStyles.label)),
                  ],
                ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                ...cart.items.map((i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text('${i.quantity}x', style: HangatTextStyles.label.copyWith(color: HangatColors.primary)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(i.menuItem.name, style: HangatTextStyles.bodyMd)),
                          Text(Formatters.currency(i.subtotal), style: HangatTextStyles.bodyMd),
                        ],
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Promo
          _sectionTitle('Kode Promo'),
          const SizedBox(height: 8),
          _buildPromo(),
          const SizedBox(height: 20),

          // Pembayaran
          _sectionTitle('Metode Pembayaran'),
          const SizedBox(height: 8),
          _buildPayment(),
          const SizedBox(height: 20),

          // Rincian harga
          _sectionTitle('Rincian Pembayaran'),
          const SizedBox(height: 8),
          _buildPriceBreakdown(),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: _buildPlaceOrderBar(selectedAddress),
    );
  }

  Widget _sectionTitle(String t) => Text(t, style: HangatTextStyles.titleMd);

  Widget _addressCard(BuildContext context, Address? selected, List<Address> list) {
    return GestureDetector(
      onTap: () => _pickAddress(context, list),
      child: _CardShell(
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: HangatColors.primarySoft, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.location_on_rounded, color: HangatColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selected?.label ?? 'Pilih alamat', style: HangatTextStyles.label),
                  if (selected != null) ...[
                    const SizedBox(height: 2),
                    Text(selected.address, style: HangatTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: HangatColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _pickAddress(BuildContext context, List<Address> list) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HangatColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih Alamat', style: HangatTextStyles.titleMd),
              const SizedBox(height: 12),
              ...list.map((a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on_outlined, color: HangatColors.primary),
                    title: Text(a.label, style: HangatTextStyles.label),
                    subtitle: Text(a.address, style: HangatTextStyles.caption),
                    onTap: () {
                      ref.read(selectedAddressProvider.notifier).state = a;
                      Navigator.pop(ctx);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromo() {
    if (_promo != null) {
      // Promo terpasang
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: HangatColors.success.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HangatColors.success.withAlpha(80)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: HangatColors.success, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_promo!.code, style: HangatTextStyles.label.copyWith(color: HangatColors.success, fontWeight: FontWeight.w700)),
                  Text(_promo!.message, style: HangatTextStyles.caption.copyWith(color: HangatColors.success)),
                ],
              ),
            ),
            GestureDetector(
              onTap: _removePromo,
              child: const Icon(Icons.close_rounded, size: 18, color: HangatColors.textMuted),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _promoCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'Masukkan kode (HANGAT / DISKON20)',
                  prefixIcon: const Icon(Icons.local_offer_outlined, size: 20),
                  errorText: _promoError,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _checkingPromo ? null : _applyPromo,
                style: ElevatedButton.styleFrom(minimumSize: const Size(80, 52)),
                child: _checkingPromo
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Pakai'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPayment() {
    return _CardShell(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        children: _payments.map((p) {
          final (value, label, icon) = p;
          final selected = _paymentMethod == value;
          return GestureDetector(
            onTap: () => setState(() => _paymentMethod = value),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: selected ? HangatColors.primary : HangatColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(child: Text(label, style: HangatTextStyles.label.copyWith(
                    color: selected ? HangatColors.text : HangatColors.textMuted))),
                  Icon(
                    selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    size: 20,
                    color: selected ? HangatColors.primary : HangatColors.border,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    return _CardShell(
      child: Column(
        children: [
          _row('Subtotal', Formatters.currency(_subtotal)),
          const SizedBox(height: 8),
          _row(
            'Ongkir',
            _effectiveDelivery == 0 ? 'Gratis' : Formatters.currency(_effectiveDelivery),
            valueColor: _effectiveDelivery == 0 ? HangatColors.success : null,
          ),
          if (_discount > 0) ...[
            const SizedBox(height: 8),
            _row('Diskon promo', '- ${Formatters.currency(_discount)}', valueColor: HangatColors.success),
          ],
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          _row('Total', Formatters.currency(_total), bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: bold ? HangatTextStyles.titleMd : HangatTextStyles.bodyMdMuted),
        Text(
          value,
          style: (bold ? HangatTextStyles.titleMd : HangatTextStyles.bodyMd)
              .copyWith(color: valueColor ?? (bold ? HangatColors.primary : null)),
        ),
      ],
    );
  }

  Widget _buildPlaceOrderBar(Address? address) {
    final canPlace = address != null && !_placing;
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
            onPressed: canPlace ? () => _placeOrder(address) : null,
            child: _placing
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Buat Pesanan', style: HangatTextStyles.label.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Text('· ${Formatters.currency(_total)}', style: HangatTextStyles.label.copyWith(color: Colors.white)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Container kartu putih konsisten.
class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HangatColors.border),
      ),
      child: child,
    );
  }
}
