import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/address.dart';
import '../../providers/address_provider.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(title: const Text('Alamat Tersimpan')),
      body: addresses.isEmpty
          ? Center(child: Text('Belum ada alamat', style: HangatTextStyles.bodyMdMuted))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _AddressCard(address: addresses[i]),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showAddSheet(context, ref),
            icon: const Icon(Icons.add_location_alt_outlined, size: 18),
            label: const Text('Tambah Alamat Baru'),
          ),
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    final labelCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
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
            Text('Tambah Alamat', style: HangatTextStyles.h3),
            const SizedBox(height: 16),
            TextField(
              controller: labelCtrl,
              decoration: const InputDecoration(labelText: 'Label', hintText: 'mis. Rumah, Kantor, Kos'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addrCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Alamat lengkap', hintText: 'Jalan, nomor, kecamatan...'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (labelCtrl.text.trim().isEmpty || addrCtrl.text.trim().isEmpty) return;
                  ref.read(addressesProvider.notifier).add(Address(
                        id: 'a${DateTime.now().millisecondsSinceEpoch}',
                        label: labelCtrl.text.trim(),
                        address: addrCtrl.text.trim(),
                        latitude: 1.13, longitude: 104.05,
                      ));
                  Navigator.pop(ctx);
                },
                child: const Text('Simpan Alamat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends ConsumerWidget {
  const _AddressCard({required this.address});
  final Address address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HangatColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault ? HangatColors.primary : HangatColors.border,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  children: [
                    Text(address.label, style: HangatTextStyles.label),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: HangatColors.primarySoft, borderRadius: BorderRadius.circular(999)),
                        child: Text('Utama', style: HangatTextStyles.caption.copyWith(
                          color: HangatColors.primaryDark, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(address.address, style: HangatTextStyles.caption),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (!address.isDefault)
                      GestureDetector(
                        onTap: () => ref.read(addressesProvider.notifier).setDefault(address.id),
                        child: Text('Jadikan utama',
                            style: HangatTextStyles.caption.copyWith(color: HangatColors.primary, fontWeight: FontWeight.w600)),
                      ),
                    if (!address.isDefault) const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => ref.read(addressesProvider.notifier).remove(address.id),
                      child: Text('Hapus',
                          style: HangatTextStyles.caption.copyWith(color: HangatColors.danger, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
