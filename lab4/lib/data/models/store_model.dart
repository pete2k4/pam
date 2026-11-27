import '../../domain/entities/product.dart';
import '../../domain/entities/store_data.dart';

class StoreModel {
  static StoreImageData _storeImageData(Map<String, dynamic> json) {
    return StoreImageData(
      asset: json['asset'] as String,
      crop: (json['crop'] as List)
          .map((value) => (value as num).toDouble())
          .toList(),
    );
  }

  static ProductColor _productColor(Map<String, dynamic> json) {
    return ProductColor(
      id: json['id'] as String,
      name: json['name'] as String,
      value: int.parse(
        (json['value'] as String).replaceFirst('#', 'FF'),
        radix: 16,
      ),
    );
  }

  static ProductReview _productReview(Map<String, dynamic> json) {
    return ProductReview(
      author: json['author'] as String,
      time: json['createdAtLabel'] as String,
      text: json['text'] as String,
      rating: (json['rating'] as num).toDouble(),
      avatar: _storeImageData(json['avatar'] as Map<String, dynamic>),
    );
  }

  static Product _product(Map<String, dynamic> json) {
    final actions = json['actions'] as Map<String, dynamic>;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String,
      categoryId: json['categoryId'] as String,
      group: ProductGroup.values.byName(json['group'] as String),
      image: _storeImageData(json['image'] as Map<String, dynamic>),
      galleryImages: (json['galleryImages'] as List)
          .map((item) => _storeImageData(item as Map<String, dynamic>))
          .toList(),
      description: json['description'] as String,
      descriptionExpanded: json['descriptionExpanded'] as bool,
      rating: (json['rating'] as num).toDouble(),
      ratingCount: json['ratingCount'] as int,
      reviewCount: json['reviewCount'] as int,
      colors: (json['availableColors'] as List)
          .map((item) => _productColor(item as Map<String, dynamic>))
          .toList(),
      selectedColor: json['selectedColor'] as String,
      sizes: List<String>.from(json['availableSizes'] as List),
      selectedSize: json['selectedSize'] as String,
      sizeAvailability: Map<String, bool>.from(json['sizeAvailability'] as Map),
      ratingBreakdown: [
        for (final row in json['ratingBreakdown'] as List)
          (
            stars: row['stars'] as int,
            percentage: (row['percentage'] as num).toDouble(),
          ),
      ],
      reviews: (json['reviews'] as List)
          .map((item) => _productReview(item as Map<String, dynamic>))
          .toList(),
      similarProductIds: List<String>.from(json['similarProductIds'] as List),
      isFavorite: actions['isFavorite'] as bool,
      canAddToCart: actions['canAddToCart'] as bool,
      addToCartLabel: actions['addToCartLabel'] as String,
    );
  }

  static StoreCategory _storeCategory(Map<String, dynamic> json) {
    return StoreCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      selected: json['selected'] as bool,
    );
  }

  static StorePromotion _storePromotion(Map<String, dynamic> json) {
    return StorePromotion(
      title: json['title'] as String,
      image: _storeImageData(json['image'] as Map<String, dynamic>),
      categoryId: json['categoryId'] as String,
      label: (json['label'] ?? json['category'] ?? '') as String,
      action: (json['action'] ?? '') as String,
    );
  }

  static StoreData fromJson(Map<String, dynamic> json) {
    final home = json['homePage'] as Map<String, dynamic>;
    return StoreData(
      name: home['storeName'] as String,
      categories: (home['categories'] as List)
          .map((item) => _storeCategory(item as Map<String, dynamic>))
          .toList(),
      hero: _storePromotion(home['heroBanner'] as Map<String, dynamic>),
      newCollection: _storePromotion(
        home['newCollection'] as Map<String, dynamic>,
      ),
      topCollections: (home['topCollections'] as List)
          .map((item) => _storePromotion(item as Map<String, dynamic>))
          .toList(),
      categoryPromos: (home['categoryPromos'] as List)
          .map((item) => _storePromotion(item as Map<String, dynamic>))
          .toList(),
      featuredIds: List<String>.from(home['featureProducts'] as List),
      recommendedIds: List<String>.from(home['recommended'] as List),
      products: (json['products'] as List)
          .map((item) => _product(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
