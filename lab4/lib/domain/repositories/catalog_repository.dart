import '../entities/cart_item.dart';
import '../entities/store_data.dart';

abstract class CatalogRepository {
  Future<StoreData> load();
  Future<int> addToCart(CartItem item);
}

class CatalogException implements Exception {
  const CatalogException(this.message);
  final String message;
}
