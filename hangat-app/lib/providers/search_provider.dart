import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/restaurant.dart';
import 'api_provider.dart';

/// Query pencarian aktif.
final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

/// Hasil pencarian restoran — refetch saat query berubah (min 1 karakter).
final searchResultsProvider = FutureProvider.autoDispose<List<Restaurant>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim();
  if (query.isEmpty) return [];
  final api = ref.watch(apiServiceProvider);
  return api.getRestaurants(search: query);
});
