import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/avatar_widget.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(title: const Text('Profil'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Kartu user
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: HangatColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                AvatarWidget(name: user.name, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: HangatTextStyles.titleMd),
                      const SizedBox(height: 4),
                      Text(user.phone, style: HangatTextStyles.bodyMdMuted),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: HangatColors.primarySoft, borderRadius: BorderRadius.circular(999)),
                        child: Text('Pelanggan', style: HangatTextStyles.caption.copyWith(
                          color: HangatColors.primaryDark, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showEditSheet(context, ref, user),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: HangatColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: HangatColors.border),
                    ),
                    child: const Icon(Icons.edit_rounded, size: 18, color: HangatColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('Akun', style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
          const SizedBox(height: 8),
          _tile(context, Icons.location_on_outlined, 'Alamat Tersimpan', () => context.push('/addresses')),
          _tile(context, Icons.local_offer_outlined, 'Voucher Saya', () => context.push('/vouchers')),

          const SizedBox(height: 16),
          Text('Bantuan', style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
          const SizedBox(height: 8),
          _tile(context, Icons.help_outline_rounded, 'Pusat Bantuan', () {}),
          _tile(context, Icons.info_outline_rounded, 'Tentang Hangat', () {}),

          const SizedBox(height: 16),
          _tile(context, Icons.logout_rounded, 'Keluar', () => context.go('/login'),
              color: HangatColors.danger, showChevron: false),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, WidgetRef ref, UserProfile user) {
    final nameCtrl = TextEditingController(text: user.name);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HangatColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: HangatColors.border, borderRadius: BorderRadius.circular(999)),
              ),
            ),
            const SizedBox(height: 20),
            Center(child: AvatarWidget(name: user.name, size: 72)),
            const SizedBox(height: 20),
            Text('Edit Profil', style: HangatTextStyles.h3),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Nomor HP',
                hintText: user.phone,
                suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 6),
            Text('Nomor HP terverifikasi tidak bisa diubah.', style: HangatTextStyles.caption),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isNotEmpty) {
                    ref.read(userProvider.notifier).update(name: nameCtrl.text.trim());
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap,
      {Color? color, bool showChevron = true}) {
    final c = color ?? HangatColors.text;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HangatColors.border),
      ),
      child: ListTile(
        leading: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color != null ? color.withAlpha(15) : HangatColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(label, style: HangatTextStyles.label.copyWith(color: c)),
        trailing: showChevron ? const Icon(Icons.chevron_right_rounded, color: HangatColors.textMuted, size: 20) : null,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      ),
    );
  }
}
