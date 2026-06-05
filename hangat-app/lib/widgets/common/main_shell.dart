import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../providers/cart_provider.dart';

// Custom ease-out curve — lebih "punchy" dari Curves.easeOut bawaan
// (Emil: "built-in easings are too weak, they lack punch")
const _kEaseOut = Cubic(0.23, 1, 0.32, 1);

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    _TabItem('/home',    Icons.home_rounded,          Icons.home_outlined,          'Beranda'),
    _TabItem('/search',  Icons.search_rounded,         Icons.search_rounded,         'Cari'),
    _TabItem('/cart',    Icons.shopping_bag_rounded,   Icons.shopping_bag_outlined,  ''),
    _TabItem('/history', Icons.receipt_long_rounded,   Icons.receipt_long_outlined,  'Pesanan'),
    _TabItem('/profile', Icons.person_rounded,         Icons.person_outlined,        'Profil'),
  ];

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/search'))  return 1;
    if (loc.startsWith('/cart'))    return 2;
    if (loc.startsWith('/history')) return 3;
    if (loc.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _currentIndex(context);
    final cartCount = ref.watch(cartCountProvider);
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _FloatingNav(
        currentIndex: currentIndex,
        tabs: _tabs,
        cartCount: cartCount,
      ),
    );
  }
}

// ─── Data class ────────────────────────────────────────────────────────────────

class _TabItem {
  const _TabItem(this.path, this.activeIcon, this.inactiveIcon, this.label);
  final String path;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
}

// ─── Floating nav container ────────────────────────────────────────────────────

class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.currentIndex, required this.tabs, this.cartCount = 0});
  final int currentIndex;
  final List<_TabItem> tabs;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: HangatColors.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              // Ambient shadow
              BoxShadow(
                color: Colors.black.withAlpha(18),
                blurRadius: 32,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              // Key shadow
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: List.generate(tabs.length, (i) {
              final isCart = i == 2;
              final isActive = currentIndex == i;
              final tab = tabs[i];

              if (isCart) {
                return Expanded(
                  child: _CartTab(
                    isActive: isActive,
                    onTap: () => context.go(tab.path),
                    icon: isActive ? tab.activeIcon : tab.inactiveIcon,
                    badgeCount: cartCount,
                  ),
                );
              }

              return Expanded(
                child: _RegularTab(
                  tab: tab,
                  isActive: isActive,
                  onTap: () => context.go(tab.path),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── Cart tab (center, elevated) ──────────────────────────────────────────────

class _CartTab extends StatefulWidget {
  const _CartTab({required this.isActive, required this.onTap, required this.icon, this.badgeCount = 0});
  final bool isActive;
  final VoidCallback onTap;
  final IconData icon;
  final int badgeCount;

  @override
  State<_CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<_CartTab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: _pressed
                  ? const Duration(milliseconds: 100)
                  : const Duration(milliseconds: 180),
              curve: _pressed ? Curves.easeIn : _kEaseOut,
              transform: Matrix4.identity()
                ..translateByDouble(0.0, _pressed ? 2.0 : -8.0, 0.0, 1.0)
                ..scaleByDouble(_pressed ? 0.90 : 1.0, _pressed ? 0.90 : 1.0, 1.0, 1.0),
              transformAlignment: Alignment.center,
              width: 56,
              height: 40,
              decoration: BoxDecoration(
                color: HangatColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _pressed
                    ? []
                    : [
                        BoxShadow(
                          color: HangatColors.primary.withAlpha(90),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Icon(widget.icon, color: Colors.white, size: 22),
            ),
            // Badge count — hanya tampil jika cartCount > 0
            if (widget.badgeCount > 0)
              Positioned(
                top: -18,
                right: -6,
                child: AnimatedScale(
                  scale: widget.badgeCount > 0 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: HangatColors.danger,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: HangatColors.surface, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        widget.badgeCount > 99 ? '99+' : '${widget.badgeCount}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Regular tab ──────────────────────────────────────────────────────────────

class _RegularTab extends StatefulWidget {
  const _RegularTab({required this.tab, required this.isActive, required this.onTap});
  final _TabItem tab;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_RegularTab> createState() => _RegularTabState();
}

class _RegularTabState extends State<_RegularTab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.isActive;
    final tab = widget.tab;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: _pressed ? Curves.easeIn : _kEaseOut,
        transform: Matrix4.identity()..scaleByDouble(_pressed ? 0.88 : 1.0, _pressed ? 0.88 : 1.0, 1.0, 1.0),
        transformAlignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon + active dot stacked
            SizedBox(
              width: 32,
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Active indicator dot behind icon
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: _kEaseOut,
                    width: isActive ? 32 : 0,
                    height: isActive ? 28 : 0,
                    decoration: BoxDecoration(
                      color: HangatColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  // Icon
                  AnimatedScale(
                    scale: isActive ? 1.15 : 1.0,
                    duration: const Duration(milliseconds: 220),
                    curve: _kEaseOut,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.85, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Icon(
                        isActive ? tab.activeIcon : tab.inactiveIcon,
                        key: ValueKey(isActive),
                        size: 20,
                        color: isActive ? HangatColors.primary : HangatColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Label
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: _kEaseOut,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? HangatColors.primary : HangatColors.textMuted,
                letterSpacing: isActive ? 0.1 : 0,
              ),
              child: Text(tab.label),
            ),
          ],
        ),
      ),
    );
  }
}
