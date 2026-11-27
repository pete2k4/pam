import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/cart_item.dart';
import '../../domain/entities/store_data.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../models/cart_request.dart';
import '../models/store_model.dart';

class CatalogRemoteDataSource {
  const CatalogRemoteDataSource(this._client);
  final http.Client _client;
  static const _timeout = Duration(seconds: 15);

  Future<StoreData> load() async {
    final response = await _client
        .get(
          Uri.https(
            'api.github.com',
            '/repos/pete2k4/pam/contents/lab3/assets/gemstore.json',
            {'ref': 'main'},
          ),
          headers: {
            'Accept': 'application/vnd.github.raw+json',
            'Cache-Control': 'no-cache, no-store',
          },
        )
        .timeout(_timeout);
    return StoreModel.fromJson(_decode(response));
  }

  Future<int> addToCart(CartItem item) async {
    final response = await _client
        .post(
          Uri.https('jsonplaceholder.typicode.com', '/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(CartRequest(item).toJson()),
        )
        .timeout(_timeout);
    return _decode(response)['id'] as int;
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CatalogException(
        'Server error (${response.statusCode}). Try again.',
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
