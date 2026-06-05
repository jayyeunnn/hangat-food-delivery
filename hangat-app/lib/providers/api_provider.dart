import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/mock/mock_api_service.dart';

/// Mode portofolio: pakai data dummy tanpa backend.
/// Set `false` untuk pakai backend Express+Prisma nyata (hangat-api).
const bool kUseMockData = true;

/// Singleton ApiService untuk seluruh app.
final apiServiceProvider = Provider<ApiService>(
  (ref) => kUseMockData ? MockApiService() : ApiService(),
);
