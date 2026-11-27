import 'product.dart';

class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.selected,
  });

  final String id;
  final String name;
  final String icon;
  final bool selected;
}

class StorePromotion {
  const StorePromotion({
    required this.title,
    required this.image,
    required this.categoryId,
    this.label = '',
    this.action = '',
  });

  final String title;
  final StoreImageData image;
  final String categoryId;
  final String label;
  final String action;
}

class StoreData {
  const StoreData({
    required this.name,
    required this.categories,
    required this.hero,
    required this.newCollection,
    required this.topCollections,
    required this.categoryPromos,
    required this.featuredIds,
    required this.recommendedIds,
    required this.products,
  });

  final String name;
  final List<StoreCategory> categories;
  final StorePromotion hero;
  final StorePromotion newCollection;
  final List<StorePromotion> topCollections;
  final List<StorePromotion> categoryPromos;
  final List<String> featuredIds;
  final List<String> recommendedIds;
  final List<Product> products;
}
