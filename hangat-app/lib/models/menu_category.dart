import 'menu_item.dart';

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    this.sortOrder = 0,
    this.items = const [],
  });

  final String id;
  final String name;
  final int sortOrder;
  final List<MenuItem> items;

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>?)
              ?.map((i) => MenuItem.fromJson(i as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
