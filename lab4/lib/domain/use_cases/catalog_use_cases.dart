import '../entities/cart_item.dart';
import '../entities/store_data.dart';
import '../repositories/catalog_repository.dart';

class GetCatalog {
  const GetCatalog(this._repository);
  final CatalogRepository _repository;

  Future<StoreData> call() => _repository.load();
}

class AddToCart {
  const AddToCart(this._repository);
  final CatalogRepository _repository;

  Future<int> call(CartItem item) => _repository.addToCart(item);
}
