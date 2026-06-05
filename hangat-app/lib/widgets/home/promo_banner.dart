import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

class _Promo {
  const _Promo({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.gradientColors,
    required this.icon,
  });
  final String label;
  final String title;
  final String subtitle;
  final String code;
  final List<Color> gradientColors;
  final IconData icon;
}

const _promos = [
  _Promo(
    label: 'Promo Hari Ini',
    title: 'Gratis Ongkir',
    subtitle: 'min. Rp 30.000',
    code: 'HANGAT',
    gradientColors: [HangatColors.primary, HangatColors.primaryDark],
    icon: Icons.delivery_dining_rounded,
  ),
  _Promo(
    label: 'Diskon Spesial',
    title: 'Hemat 20%',
    subtitle: 'untuk semua menu',
    code: 'DISKON20',
    gradientColors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
    icon: Icons.percent_rounded,
  ),
  _Promo(
    label: 'Hemat Lebih',
    title: 'Potong Rp 5.000',
    subtitle: 'min. pembelian Rp 20.000',
    code: 'POTONG5K',
    gradientColors: [Color(0xFF059669), Color(0xFF047857)],
    icon: Icons.savings_rounded,
  ),
];

class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final _ctrl = PageController();
  int _current = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_current + 1) % _promos.length;
      _ctrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 110,
          child: PageView.builder(
            controller: _ctrl,
            itemCount: _promos.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _PromoCard(promo: _promos[i]),
          ),
        ),
        const SizedBox(height: 8),
        // Dot indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promos.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: _current == i ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: _current == i ? HangatColors.primary : HangatColors.border,
              borderRadius: BorderRadius.circular(999),
            ),
          )),
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo});
  final _Promo promo;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: promo.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 110, height: 110,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(18),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -32,
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          promo.label,
                          style: HangatTextStyles.caption.copyWith(color: Colors.white, fontSize: 11),
                        ),
                      ),
                      Text(
                        promo.title,
                        style: HangatTextStyles.titleMd.copyWith(color: Colors.white, height: 1.2),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.local_offer_rounded, color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            'Kode: ',
                            style: HangatTextStyles.caption.copyWith(color: Colors.white.withAlpha(200)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(55),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              promo.code,
                              style: HangatTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(promo.icon, size: 60, color: Colors.white.withAlpha(40)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
