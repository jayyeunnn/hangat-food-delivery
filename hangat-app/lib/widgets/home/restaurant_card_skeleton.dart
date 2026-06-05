import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../app/theme/colors.dart';

class RestaurantCardSkeleton extends StatelessWidget {
  const RestaurantCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: HangatColors.border,
      highlightColor: HangatColors.surface,
      child: Container(
        decoration: BoxDecoration(
          color: HangatColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                width: double.infinity,
                height: 140,
                color: HangatColors.border,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Container(width: 160, height: 16, decoration: _pill),
                  const SizedBox(height: 8),
                  // Category
                  Container(width: 100, height: 12, decoration: _pill),
                  const SizedBox(height: 10),
                  // Meta row
                  Row(
                    children: [
                      Container(width: 32, height: 12, decoration: _pill),
                      const SizedBox(width: 8),
                      Container(width: 40, height: 12, decoration: _pill),
                      const SizedBox(width: 8),
                      Container(width: 64, height: 12, decoration: _pill),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration get _pill => BoxDecoration(
    color: HangatColors.border,
    borderRadius: BorderRadius.circular(6),
  );
}
