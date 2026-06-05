import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/address.dart';
import '../services/mock/mock_data.dart';

/// Daftar alamat tersimpan (editable, mode portofolio).
class AddressNotifier extends StateNotifier<List<Address>> {
  AddressNotifier() : super(List.of(MockData.addresses));

  void add(Address a) {
    // Kalau alamat baru di-set default, reset default lain.
    if (a.isDefault) {
      state = [...state.map((x) => _copyDefault(x, false)), a];
    } else {
      state = [...state, a];
    }
  }

  void setDefault(String id) {
    state = state.map((a) => _copyDefault(a, a.id == id)).toList();
  }

  void remove(String id) {
    state = state.where((a) => a.id != id).toList();
  }

  Address _copyDefault(Address a, bool isDefault) => Address(
        id: a.id, label: a.label, address: a.address,
        latitude: a.latitude, longitude: a.longitude, isDefault: isDefault,
      );
}

final addressesProvider =
    StateNotifierProvider<AddressNotifier, List<Address>>((ref) => AddressNotifier());

/// Alamat terpilih untuk pengiriman (default: yang is_default / pertama).
final selectedAddressProvider = StateProvider<Address?>((ref) {
  final list = ref.watch(addressesProvider);
  if (list.isEmpty) return null;
  return list.firstWhere((a) => a.isDefault, orElse: () => list.first);
});
