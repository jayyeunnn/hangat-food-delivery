import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../providers/review_provider.dart';

/// Tampilkan bottom sheet untuk memberi ulasan order.
Future<void> showReviewSheet(BuildContext context, {
  required String orderId,
  required String restaurantName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: HangatColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _ReviewSheet(orderId: orderId, restaurantName: restaurantName),
  );
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.orderId, required this.restaurantName});
  final String orderId;
  final String restaurantName;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  int _rating = 0;
  final _commentCtrl = TextEditingController();

  static const _labels = ['', 'Buruk', 'Kurang', 'Cukup', 'Bagus', 'Luar Biasa'];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0) return;
    HapticFeedback.mediumImpact();
    // Tangkap messenger SEBELUM pop — context sheet jadi defunct setelah pop.
    final messenger = ScaffoldMessenger.of(context);
    ref.read(reviewsProvider.notifier).submit(
          widget.orderId,
          _rating,
          _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim(),
        );
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Terima kasih atas ulasanmu!'),
        backgroundColor: HangatColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: HangatColors.border, borderRadius: BorderRadius.circular(999)),
          ),
          const SizedBox(height: 20),
          Text('Beri Ulasan', style: HangatTextStyles.h3),
          const SizedBox(height: 4),
          Text(widget.restaurantName, style: HangatTextStyles.bodyMdMuted),
          const SizedBox(height: 20),
          // Bintang
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _rating = star);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 44,
                    color: star <= _rating ? HangatColors.accent : HangatColors.border,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 20,
            child: Text(
              _labels[_rating],
              style: HangatTextStyles.label.copyWith(color: HangatColors.accent, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            style: HangatTextStyles.bodyMd,
            decoration: const InputDecoration(
              hintText: 'Ceritakan pengalamanmu (opsional)...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: AnimatedOpacity(
              opacity: _rating == 0 ? 0.5 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: ElevatedButton(
                onPressed: _rating == 0 ? null : _submit,
                child: const Text('Kirim Ulasan'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
