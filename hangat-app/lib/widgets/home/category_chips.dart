import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

class _Category {
  const _Category(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _categories = [
  _Category('Semua',    Icons.apps_rounded),
  _Category('Nasi',     Icons.rice_bowl_rounded),
  _Category('Bakso',    Icons.soup_kitchen_rounded),
  _Category('Mie',      Icons.ramen_dining_rounded),
  _Category('Minuman',  Icons.local_cafe_rounded),
  _Category('Dessert',  Icons.icecream_rounded),
  _Category('Snack',    Icons.fastfood_rounded),
];

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final isSelected = cat.label == selected;
          return GestureDetector(
            onTap: () => onSelected(cat.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? HangatColors.primary : HangatColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected ? HangatColors.primary : HangatColors.border,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: HangatColors.primary.withAlpha(50), blurRadius: 8, offset: const Offset(0, 2))]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat.icon,
                    size: 15,
                    color: isSelected ? Colors.white : HangatColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    cat.label,
                    style: HangatTextStyles.label.copyWith(
                      fontSize: 13,
                      color: isSelected ? Colors.white : HangatColors.text,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
