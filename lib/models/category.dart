class Category {
  final int? id;
  final String name;
  final String icon; // emoji
  final String color; // hex string, ex: #FF6B6B
  final String categoryType; // 'income' | 'expense'
  final int isDefault;
  final int isActive;
  final int sortOrder;

  Category({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.categoryType,
    this.isDefault = 1,
    this.isActive = 1,
    this.sortOrder = 0,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'category_type': categoryType,
        'is_default': isDefault,
        'is_active': isActive,
        'sort_order': sortOrder,
      };

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int?,
        name: m['name'] as String,
        icon: m['icon'] as String,
        color: m['color'] as String,
        categoryType: m['category_type'] as String,
        isDefault: (m['is_default'] as int?) ?? 1,
        isActive: (m['is_active'] as int?) ?? 1,
        sortOrder: (m['sort_order'] as int?) ?? 0,
      );
}
