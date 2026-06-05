import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
}

const _pages = [
  _OnboardingPage(
    icon: Icons.storefront_rounded,
    title: 'Semua warung\nfavoritmu',
    subtitle: 'Dari nasi padang Bu Ida sampai bakso legendaris — semua ada. Dekat, lokal, dan terpercaya.',
    bgColor: Color(0xFFFFEDD5),
    iconColor: HangatColors.primary,
  ),
  _OnboardingPage(
    icon: Icons.delivery_dining_rounded,
    title: 'Tiba cepat,\ntiba hangat',
    subtitle: 'Pesan sekarang, lacak real-time. Kamu tahu pesananmu ada di mana sampai ketuk pintu.',
    bgColor: Color(0xFFDCFCE7),
    iconColor: HangatColors.success,
  ),
  _OnboardingPage(
    icon: Icons.local_fire_department_rounded,
    title: 'Makanan favorit,\ntiba selagi hangat',
    subtitle: 'Dukung warung lokal sekitarmu. Tidak ada komisi besar, harga lebih jujur untuk semua.',
    bgColor: Color(0xFFFEF3C7),
    iconColor: HangatColors.accent,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_page < _pages.length - 1) {
      if (reduceMotion) {
        _ctrl.jumpToPage(_page + 1);
      } else {
        _ctrl.nextPage(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOut,
        );
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HangatColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text('Lewati', style: HangatTextStyles.label.copyWith(color: HangatColors.textMuted)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _PageContent(page: _pages[i]),
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _page == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _page == i ? HangatColors.primary : HangatColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              )),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: _next,
                child: Text(_page < _pages.length - 1 ? 'Lanjut' : 'Mulai Pesan'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page});
  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon box dengan warna unik per slide
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: page.bgColor,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(page.icon, size: 80, color: page.iconColor),
          ),
          const SizedBox(height: 40),
          Text(page.title, style: HangatTextStyles.h1, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(
            page.subtitle,
            style: HangatTextStyles.bodyLgMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
