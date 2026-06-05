import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../providers/restaurant_provider.dart';
import '../../widgets/home/promo_banner.dart';
import '../../widgets/home/category_chips.dart';
import '../../widgets/home/restaurant_card.dart';
import '../../widgets/home/restaurant_card_skeleton.dart';
import '../../widgets/common/error_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final int _notifCount = 2;

  /// Sapa user sesuai waktu hari ini.
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Future<void> _onRefresh() async {
    ref.invalidate(restaurantsProvider);
    await ref.read(restaurantsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final restaurantsAsync = ref.watch(restaurantsProvider);

    return Scaffold(
      backgroundColor: HangatColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          color: HangatColors.primary,
          backgroundColor: HangatColors.surface,
          displacement: 20,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),

              // Search bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: GestureDetector(
                    onTap: () => context.go('/search'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: HangatColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: HangatColors.textMuted, size: 20),
                          const SizedBox(width: 12),
                          Text('Cari restoran atau menu...', style: HangatTextStyles.bodyMdMuted),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: const PromoBanner(),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 4),
                  child: CategoryChips(
                    selected: selectedCategory,
                    onSelected: (cat) =>
                        ref.read(selectedCategoryProvider.notifier).state = cat,
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Terdekat', style: HangatTextStyles.titleMd),
                      GestureDetector(
                        onTap: () => context.go('/search'),
                        child: Text('Lihat semua', style: HangatTextStyles.label.copyWith(color: HangatColors.primary)),
                      ),
                    ],
                  ),
                ),
              ),

              // Restaurant list — loading / error / data
              restaurantsAsync.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: 3,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, __) => const RestaurantCardSkeleton(),
                  ),
                ),
                error: (err, _) => SliverToBoxAdapter(
                  child: ErrorState(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(restaurantsProvider),
                  ),
                ),
                data: (restaurants) {
                  if (restaurants.isEmpty) {
                    return const SliverToBoxAdapter(child: _EmptyRestaurants());
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: restaurants.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => RestaurantCard(
                        restaurant: restaurants[i],
                        onTap: () => context.push('/restaurant/${restaurants[i].id}'),
                      ),
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: HangatColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text('Dikirim ke', style: HangatTextStyles.caption),
                  ],
                ),
                Row(
                  children: [
                    Text('Rumah', style: HangatTextStyles.label),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: HangatColors.text),
                  ],
                ),
                const SizedBox(height: 12),
                Text('$_greeting, Andi', style: HangatTextStyles.h2),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              // TODO: Navigate ke notifikasi
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: HangatColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.notifications_outlined, color: HangatColors.primary, size: 22),
                ),
                if (_notifCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: HangatColors.danger,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: HangatColors.background, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          _notifCount > 9 ? '9+' : '$_notifCount',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white, height: 1),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRestaurants extends StatelessWidget {
  const _EmptyRestaurants();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        children: [
          Icon(Icons.storefront_outlined, size: 64, color: HangatColors.border),
          const SizedBox(height: 16),
          Text('Belum ada restoran', style: HangatTextStyles.titleMd, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Tidak ada restoran untuk kategori ini di sekitarmu. Coba kategori lain.',
            style: HangatTextStyles.bodyMdMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
