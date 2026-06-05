import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/restaurant.dart';
import '../models/menu_category.dart';
import '../models/address.dart';
import '../models/promo_result.dart';
import 'api_exception.dart';

/// Client HTTP terpusat ke Hangat API.
/// Semua request lewat sini agar error handling konsisten.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(milliseconds: AppConfig.connectTimeoutMs),
              receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeoutMs),
              headers: {'Content-Type': 'application/json'},
            ));

  final Dio _dio;

  /// Set / hapus Firebase ID token untuk request terautentikasi.
  void setAuthToken(String? token) {
    if (token == null) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // ── Restaurants ──────────────────────────────────────────────────────────

  /// GET /restaurants — optional lokasi untuk hitung jarak + ongkir.
  Future<List<Restaurant>> getRestaurants({
    double? lat,
    double? lng,
    String? search,
    String? category,
  }) async {
    try {
      final res = await _dio.get('/restaurants', queryParameters: {
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (search != null && search.isNotEmpty) 'search': search,
        if (category != null && category != 'Semua') 'category': category,
      });
      final data = res.data['data'] as List<dynamic>;
      return data.map((e) => Restaurant.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// GET /restaurants/:id — detail satu restoran.
  Future<Restaurant> getRestaurant(String id, {double? lat, double? lng}) async {
    try {
      final res = await _dio.get('/restaurants/$id', queryParameters: {
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      });
      return Restaurant.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// GET /restaurants/:id/menu — menu dikelompokkan per kategori.
  Future<List<MenuCategory>> getRestaurantMenu(String id) async {
    try {
      final res = await _dio.get('/restaurants/$id/menu');
      final cats = res.data['categories'] as List<dynamic>;
      return cats.map((e) => MenuCategory.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ── Address & Promo ────────────────────────────────────────────────────────

  /// Daftar alamat tersimpan user. (Backend nyata: butuh endpoint + auth.)
  Future<List<Address>> getAddresses() async {
    try {
      final res = await _dio.get('/addresses');
      final data = res.data['data'] as List<dynamic>;
      return data.map((e) => Address.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// POST /promo/validate — preview diskon sebelum checkout.
  Future<PromoResult> validatePromo(String code, int subtotal, int deliveryFee) async {
    try {
      final res = await _dio.post('/promo/validate', data: {
        'code': code,
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
      });
      final d = res.data as Map<String, dynamic>;
      return PromoResult(
        valid: d['valid'] as bool? ?? true,
        code: d['code'] as String? ?? code,
        discount: (d['discount'] as num?)?.toInt() ?? 0,
        deliveryFeeOverride: (d['delivery_fee_override'] as num?)?.toInt(),
        message: 'Promo diterapkan!',
      );
    } on DioException catch (e) {
      // 400 dari server = promo tidak valid → kembalikan pesan, bukan throw.
      if (e.response?.statusCode == 400) {
        final msg = (e.response?.data is Map && e.response?.data['message'] is String)
            ? e.response!.data['message'] as String
            : 'Kode promo tidak valid.';
        return PromoResult.invalid(msg);
      }
      throw ApiException.fromDio(e);
    }
  }
}
