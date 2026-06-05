import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// State error generik dengan tombol coba lagi.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.compact = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 64 : 88,
            height: compact ? 64 : 88,
            decoration: BoxDecoration(
              color: HangatColors.danger.withAlpha(20),
              borderRadius: BorderRadius.circular(compact ? 20 : 28),
            ),
            child: Icon(
              Icons.cloud_off_rounded,
              size: compact ? 32 : 44,
              color: HangatColors.danger,
            ),
          ),
          const SizedBox(height: 16),
          Text('Gagal memuat', style: HangatTextStyles.titleMd, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: HangatTextStyles.bodyMdMuted, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(160, 48)),
            ),
          ],
        ],
      ),
    );
  }
}
