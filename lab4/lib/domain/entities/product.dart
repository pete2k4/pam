enum ProductGroup {
  all('All products'),
  featured('Feature Products'),
  recommended('Recommended'),
  similar('Similar Product');

  const ProductGroup(this.label);
  final String label;
}

class StoreImageData {
  const StoreImageData({required this.asset, required this.crop});

  final String asset;
  final List<double> crop;
}

class ProductColor {
  const ProductColor({
    required this.id,
    required this.name,
    required this.value,
  });

  final String id;
  final String name;
  final int value;
}

class ProductReview {
  const ProductReview({
    required this.author,
    required this.time,
    required this.text,
    required this.rating,
    required this.avatar,
  });

  final String author;
  final String time;
  final String text;
  final double rating;
  final StoreImageData avatar;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.categoryId,
    required this.group,
    required this.image,
    required this.galleryImages,
    required this.description,
    required this.descriptionExpanded,
    required this.rating,
    required this.ratingCount,
    required this.reviewCount,
    required this.colors,
    required this.selectedColor,
    required this.sizes,
    required this.selectedSize,
    required this.sizeAvailability,
    required this.ratingBreakdown,
    required this.reviews,
    required this.similarProductIds,
    required this.isFavorite,
    required this.canAddToCart,
    required this.addToCartLabel,
  });

  final String id;
  final String name;
  final double price;
  final String currency;
  final String categoryId;
  final ProductGroup group;
  final StoreImageData image;
  final List<StoreImageData> galleryImages;
  final String description;
  final bool descriptionExpanded;
  final double rating;
  final int ratingCount;
  final int reviewCount;
  final List<ProductColor> colors;
  final String selectedColor;
  final List<String> sizes;
  final String selectedSize;
  final Map<String, bool> sizeAvailability;
  final List<({int stars, double percentage})> ratingBreakdown;
  final List<ProductReview> reviews;
  final List<String> similarProductIds;
  final bool isFavorite;
  final bool canAddToCart;
  final String addToCartLabel;

  String get priceLabel {
    final symbol = currency == 'USD' ? '\$' : currency;
    return '$symbol ${price.toStringAsFixed(2)}';
  }
}
