import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../models/restaurant.dart';
import '../../utils/formatters.dart';

class RestaurantCard extends StatefulWidget {
  const RestaurantCard({super.key, required this.restaurant, required this.onTap});

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  State<RestaurantCard> createState() => _RestaurantCardState();
}

class _RestaurantCardState extends State<RestaurantCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final isOpen = r.isOpen;

    return GestureDetector(
      onTapDown: isOpen
          ? (_) {
              HapticFeedback.selectionClick();
              setState(() => _pressed = true);
            }
          : null,
      onTapUp: isOpen
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: _pressed
            ? const Duration(milliseconds: 80)
            : const Duration(milliseconds: 200),
        curve: _pressed ? Curves.easeIn : Curves.easeOut,
        transform: Matrix4.identity()
          ..scaleByDouble(_pressed ? 0.97 : 1.0, _pressed ? 0.97 : 1.0, 1.0, 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: HangatColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(_pressed ? 8 : 15),
              blurRadius: _pressed ? 4 : 8,
              offset: Offset(0, _pressed ? 1 : 2),
            ),
          ],
        ),
        child: Opacity(
          opacity: isOpen ? 1.0 : 0.55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: r.imageUrl != null
                          ? CachedNetworkImage(
                              imageUrl: r.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(color: HangatColors.primarySoft),
                              errorWidget: (_, __, ___) => _placeholder,
                            )
                          : _placeholder,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: HangatColors.surface.withAlpha(240),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: HangatColors.accent),
                            const SizedBox(width: 2),
                            Text(
                              r.rating.toStringAsFixed(1),
                              style: HangatTextStyles.caption.copyWith(
                                color: HangatColors.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isOpen)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: HangatColors.danger,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Tutup',
                            style: HangatTextStyles.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name, style: HangatTextStyles.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(r.categoryLabel, style: HangatTextStyles.bodyMdMuted),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (r.distanceKm != null) ...[
                          const Icon(Icons.location_on_outlined, size: 13, color: HangatColors.textMuted),
                          const SizedBox(width: 2),
                          Text('${r.distanceKm!.toStringAsFixed(1)} km', style: HangatTextStyles.caption),
                          const SizedBox(width: 8),
                        ],
                        if (r.deliveryFee != null) ...[
                          Icon(
                            Icons.delivery_dining_outlined,
                            size: 13,
                            color: r.deliveryFee == 0 ? HangatColors.success : HangatColors.textMuted,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            r.deliveryFee == 0 ? 'Gratis Ongkir' : Formatters.currency(r.deliveryFee!),
                            style: HangatTextStyles.caption.copyWith(
                              color: r.deliveryFee == 0 ? HangatColors.success : HangatColors.textMuted,
                              fontWeight: r.deliveryFee == 0 ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                        if (!isOpen) ...[
                          const Spacer(),
                          Text('Buka lagi besok', style: HangatTextStyles.caption.copyWith(color: HangatColors.textMuted)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _placeholder => Container(
        color: HangatColors.primarySoft,
        child: const Icon(Icons.storefront_rounded, size: 48, color: HangatColors.primary),
      );
}
