import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../providers/search_provider.dart';
import '../../widgets/home/restaurant_card.dart';
import '../../widgets/home/restaurant_card_skeleton.dart';
import '../../widgets/common/error_state.dart';

const _suggestions = ['Nasi Goreng', 'Bakso', 'Sate', 'Kopi', 'Ayam Geprek', 'Es Teler'];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  void _applySuggestion(String s) {
    _ctrl.text = s;
    ref.read(searchQueryProvider.notifier).state = s;
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: HangatColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.go('/home'),
              ),
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: HangatColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HangatColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, size: 20, color: HangatColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          focusNode: _focus,
                          onChanged: _onChanged,
                          textInputAction: TextInputAction.search,
                          style: HangatTextStyles.bodyMd,
                          decoration: InputDecoration(
                            hintText: 'Cari restoran atau menu...',
                            hintStyle: HangatTextStyles.bodyMdMuted,
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (_ctrl.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _ctrl.clear();
                            ref.read(searchQueryProvider.notifier).state = '';
                          },
                          child: const Icon(Icons.cancel_rounded, size: 18, color: HangatColors.textMuted),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: query.trim().isEmpty
          ? _buildSuggestions()
          : results.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, __) => const RestaurantCardSkeleton(),
              ),
              error: (err, _) => Center(
                child: ErrorState(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(searchResultsProvider),
                ),
              ),
              data: (list) {
                if (list.isEmpty) return _buildNoResults(query);
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => RestaurantCard(
                    restaurant: list[i],
                    onTap: () => context.push('/restaurant/${list[i].id}'),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSuggestions() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Pencarian Populer', style: HangatTextStyles.titleMd),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _suggestions.map((s) => GestureDetector(
                onTap: () => _applySuggestion(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: HangatColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: HangatColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.trending_up_rounded, size: 15, color: HangatColors.primary),
                      const SizedBox(width: 6),
                      Text(s, style: HangatTextStyles.label),
                    ],
                  ),
                ),
              )).toList(),
        ),
      ],
    );
  }

  Widget _buildNoResults(String query) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: HangatColors.border),
          const SizedBox(height: 16),
          Text('Tidak ditemukan', style: HangatTextStyles.titleMd, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Tidak ada hasil untuk "$query". Coba kata kunci lain.',
            style: HangatTextStyles.bodyMdMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
