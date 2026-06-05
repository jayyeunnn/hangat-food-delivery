import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/theme/text_styles.dart';

/// Avatar dengan gradient warm + inisial nama sebagai fallback.
/// Ketika foto tersedia, tampilkan foto. Ketika tidak, tampilkan
/// inisial di atas gradient yang di-generate dari nama.
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 48,
  });

  final String name;
  final String? imageUrl;
  final double size;

  String get _initials {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  /// Generate warna gradient yang konsisten dari nama (deterministik).
  List<Color> get _gradientColors {
    final hash = name.codeUnits.fold(0, (prev, c) => (prev * 31 + c) & 0xFFFFFF);
    const palettes = [
      [Color(0xFFEA580C), Color(0xFFC2410C)], // primary orange
      [Color(0xFF7C3AED), Color(0xFF5B21B6)], // purple
      [Color(0xFF059669), Color(0xFF047857)], // green
      [Color(0xFF2563EB), Color(0xFF1D4ED8)], // blue
      [Color(0xFFDB2777), Color(0xFFBE185D)], // pink
      [Color(0xFFD97706), Color(0xFFB45309)], // amber
    ];
    return palettes[hash % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _gradient,
                errorWidget: (_, __, ___) => _gradient,
              )
            : _gradient,
      ),
    );
  }

  Widget get _gradient => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: _gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Text(
        _initials,
        style: HangatTextStyles.label.copyWith(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    ),
  );
}
