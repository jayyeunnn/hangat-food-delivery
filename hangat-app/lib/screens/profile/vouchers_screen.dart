import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

class _Voucher {
  const _Voucher(this.code, this.title, this.subtitle, this.color, this.icon);
  final String code;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
}

const _vouchers = [
  _Voucher('HANGAT', 'Gratis Ongkir', 'Min. order Rp 30.000', HangatColors.primary, Icons.delivery_dining_rounded),
  _Voucher('DISKON20', 'Diskon 20%', 'Min. order Rp 25.000', Color(0xFF7C3AED), Icons.percent_rounded),
  _Voucher('POTONG5K', 'Potong Rp 5.000', 'Min. order Rp 20.000', Color(0xFF059669), Icons.savings_rounded),
];

class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(title: const Text('Voucher Saya')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _vouchers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _VoucherCard(voucher: _vouchers[i]),
      ),
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.voucher});
  final _Voucher voucher;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HangatColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Strip warna kiri + ikon
            Container(
              width: 72,
              color: voucher.color.withAlpha(25),
              child: Icon(voucher.icon, color: voucher.color, size: 32),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(voucher.title, style: HangatTextStyles.label),
                    const SizedBox(height: 2),
                    Text(voucher.subtitle, style: HangatTextStyles.caption),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: voucher.color.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: voucher.color.withAlpha(60)),
                          ),
                          child: Text(voucher.code, style: HangatTextStyles.caption.copyWith(
                            color: voucher.color, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: voucher.code));
                            HapticFeedback.selectionClick();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Kode ${voucher.code} disalin'),
                                backgroundColor: voucher.color,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Text('Salin',
                              style: HangatTextStyles.caption.copyWith(color: voucher.color, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
