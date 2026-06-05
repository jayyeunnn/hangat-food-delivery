import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/menu_item.dart';
import '../../models/restaurant.dart';
import '../../providers/cart_provider.dart';
import '../../utils/formatters.dart';

/// Bottom sheet detail menu — foto besar, deskripsi, qty, catatan, tombol tambah.
/// Mengembalikan true jika item ditambahkan (untuk konfirmasi ganti resto ditangani di sini).
Future<void> showMenuItemSheet(
  BuildContext context, {
  required Restaurant restaurant,
  required MenuItem item,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HangatColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _MenuItemSheet(restaurant: restaurant, item: item),
  );
}

class _MenuItemSheet extends ConsumerStatefulWidget {
  const _MenuItemSheet({required this.restaurant, required this.item});
  final Restaurant restaurant;
  final MenuItem item;

  @override
  ConsumerState<_MenuItemSheet> createState() => _MenuItemSheetState();
}

class _MenuItemSheetState extends ConsumerState<_MenuItemSheet> {
  int _qty = 1;
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _addToCart() {
    final cart = ref.read(cartProvider.notifier);
    HapticFeedback.mediumImpact();
    // Tangkap messenger SEBELUM pop — context sheet defunct setelah pop.
    final messenger = ScaffoldMessenger.of(context);

    void doAdd() {
      cart.addItem(
        widget.restaurant,
        widget.item,
        quantity: _qty,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text('$_qty ${widget.item.name} ditambahkan'),
          backgroundColor: HangatColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    if (cart.isDifferentRestaurant(widget.restaurant.id)) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: HangatColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Ganti keranjang?', style: HangatTextStyles.titleMd),
          content: Text(
            'Keranjangmu berisi item dari restoran lain. Mau ganti dengan pesanan dari ${widget.restaurant.name}?',
            style: HangatTextStyles.bodyMdMuted,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Batal', style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
            ),
            ElevatedButton(
              onPressed: () { Navigator.pop(ctx); doAdd(); },
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
    } else {
      doAdd();
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Foto besar dengan tombol close
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: item.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: HangatColors.primarySoft),
                        errorWidget: (_, __, ___) => Container(
                          color: HangatColors.primarySoft,
                          child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 48),
                        ),
                      )
                    : Container(
                        color: HangatColors.primarySoft,
                        child: const Icon(Icons.restaurant_rounded, color: HangatColors.primary, size: 48),
                      ),
              ),
            ),
            Positioned(
              top: 12, right: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: HangatColors.surface.withAlpha(230), shape: BoxShape.circle),
                  child: const Icon(Icons.close_rounded, size: 20, color: HangatColors.text),
                ),
              ),
            ),
          ],
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: HangatTextStyles.h3),
                const SizedBox(height: 4),
                Text(Formatters.currency(item.price),
                    style: HangatTextStyles.titleMd.copyWith(color: HangatColors.primary)),
                if (item.description != null) ...[
                  const SizedBox(height: 12),
                  Text(item.description!, style: HangatTextStyles.bodyMd.copyWith(color: HangatColors.textMuted, height: 1.5)),
                ],
                const SizedBox(height: 20),
                Text('Catatan untuk penjual', style: HangatTextStyles.label),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  style: HangatTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText: 'mis. tidak pedas, tanpa bawang...',
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        // Footer: stepper + tombol tambah
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Row(
              children: [
                // Stepper qty
                Container(
                  decoration: BoxDecoration(
                    color: HangatColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: HangatColors.border),
                  ),
                  child: Row(
                    children: [
                      _stepBtn(Icons.remove_rounded, () {
                        if (_qty > 1) setState(() => _qty--);
                        HapticFeedback.selectionClick();
                      }),
                      SizedBox(
                        width: 32,
                        child: Text('$_qty', textAlign: TextAlign.center,
                            style: HangatTextStyles.titleMd),
                      ),
                      _stepBtn(Icons.add_rounded, () {
                        setState(() => _qty++);
                        HapticFeedback.selectionClick();
                      }),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: item.isAvailable ? _addToCart : null,
                    child: Text(
                      item.isAvailable
                          ? 'Tambah · ${Formatters.currency(item.price * _qty)}'
                          : 'Habis',
                      style: HangatTextStyles.label.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: 44, height: 48, child: Icon(icon, size: 20, color: HangatColors.primary)),
      );
}
