import 'package:dio/dio.dart';

/// Exception terstruktur dari API — pesan sudah ramah untuk ditampilkan ke user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Konversi DioException menjadi ApiException dengan pesan Indonesia.
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Koneksi timeout. Periksa jaringanmu lalu coba lagi.');
      case DioExceptionType.connectionError:
        return const ApiException('Tidak bisa terhubung ke server. Pastikan kamu online.');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final data = e.response?.data;
        String msg = 'Terjadi kesalahan pada server.';
        if (data is Map && data['message'] is String) {
          msg = data['message'] as String;
        }
        return ApiException(msg, statusCode: code);
      case DioExceptionType.cancel:
        return const ApiException('Permintaan dibatalkan.');
      default:
        return const ApiException('Terjadi kesalahan. Coba lagi nanti.');
    }
  }

  @override
  String toString() => message;
}
