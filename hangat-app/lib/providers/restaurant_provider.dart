import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/restaurant.dart';
import '../models/menu_category.dart';
import 'api_provider.dart';

/// Filter aktif untuk daftar restoran (kategori yang dipilih di Home).
final selectedCategoryProvider = StateProvider<String>((ref) => 'Semua');

/// Lokasi user (MVP: hardcode area Batam dari alamat default seed).
/// Diganti dengan location_service nyata pada task lokasi.
const _defaultLat = 1.1304;
const _defaultLng = 104.0532;

/// Daftar restoran terdekat — auto-refetch saat kategori berubah.
final restaurantsProvider = FutureProvider.autoDispose<List<Restaurant>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  final category = ref.watch(selectedCategoryProvider);
  return api.getRestaurants(lat: _defaultLat, lng: _defaultLng, category: category);
});

/// Detail satu restoran (by id).
final restaurantDetailProvider =
    FutureProvider.autoDispose.family<Restaurant, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return api.getRestaurant(id, lat: _defaultLat, lng: _defaultLng);
});

/// Menu satu restoran (by id), dikelompokkan per kategori.
final restaurantMenuProvider =
    FutureProvider.autoDispose.family<List<MenuCategory>, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return api.getRestaurantMenu(id);
});
