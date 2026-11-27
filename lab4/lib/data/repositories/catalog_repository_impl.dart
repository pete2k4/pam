import 'dart:async';

import 'package:http/http.dart' as http;

import '../../domain/entities/cart_item.dart';
import '../../domain/entities/store_data.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../data_sources/catalog_remote_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remote);
  final CatalogRemoteDataSource _remote;

  @override
  Future<StoreData> load() => _request(_remote.load);

  @override
  Future<int> addToCart(CartItem item) =>
      _request(() => _remote.addToCart(item));

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const CatalogException(
        'The server took too long. Check your internet and retry.',
      );
    } on http.ClientException {
      throw const CatalogException(
        'No internet connection. Check your connection and retry.',
      );
    } on FormatException {
      throw const CatalogException('The server returned invalid JSON.');
    } on TypeError {
      throw const CatalogException('The server returned unexpected data.');
    } on ArgumentError {
      throw const CatalogException(
        'The server returned unsupported catalog values.',
      );
    }
  }
}
