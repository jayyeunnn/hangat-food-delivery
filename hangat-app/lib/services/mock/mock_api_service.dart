import '../api_service.dart';
import '../../models/restaurant.dart';
import '../../models/menu_category.dart';
import '../../models/address.dart';
import '../../models/promo_result.dart';
import 'mock_data.dart';

/// Implementasi ApiService berbasis data dummy (mode portofolio).
/// Method sama persis dengan ApiService — tinggal swap di apiServiceProvider
/// untuk kembali ke backend nyata.
class MockApiService extends ApiService {
  // Simulasi latency jaringan agar skeleton loading tetap terlihat.
  static const _delay = Duration(milliseconds: 900);

  @override
  void setAuthToken(String? token) {
    // No-op di mode mock.
  }

  @override
  Future<List<Restaurant>> getRestaurants({
    double? lat,
    double? lng,
    String? search,
    String? category,
  }) async {
    await Future.delayed(_delay);
    var list = List<Restaurant>.from(MockData.restaurants);

    // Filter kategori
    if (category != null && category != 'Semua') {
      list = list
          .where((r) => r.categories.any((c) => c.name.toLowerCase() == category.toLowerCase()))
          .toList();
    }

    // Filter pencarian (nama resto / deskripsi / nama menu di dalamnya)
    if (search != null && search.trim().isNotEmpty) {
      final q = search.toLowerCase();
      list = list.where((r) {
        final matchResto = r.name.toLowerCase().contains(q) ||
            (r.description?.toLowerCase().contains(q) ?? false);
        final matchMenu = (MockData.menus[r.id] ?? const [])
            .any((cat) => cat.items.any((item) => item.name.toLowerCase().contains(q)));
        return matchResto || matchMenu;
      }).toList();
    }

    // Urutkan: buka dulu, lalu terdekat
    list.sort((a, b) {
      if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
      return (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999);
    });

    return list;
  }

  @override
  Future<Restaurant> getRestaurant(String id, {double? lat, double? lng}) async {
    await Future.delayed(_delay);
    return MockData.restaurants.firstWhere(
      (r) => r.id == id,
      orElse: () => throw Exception('Restoran tidak ditemukan'),
    );
  }

  @override
  Future<List<MenuCategory>> getRestaurantMenu(String id) async {
    await Future.delayed(_delay);
    return MockData.menus[id] ?? const [];
  }

  @override
  Future<List<Address>> getAddresses() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.addresses;
  }

  @override
  Future<PromoResult> validatePromo(String code, int subtotal, int deliveryFee) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockData.validatePromo(code, subtotal, deliveryFee);
  }
}
