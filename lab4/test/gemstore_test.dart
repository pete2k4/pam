import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laborator_4/data/data_sources/catalog_remote_data_source.dart';
import 'package:laborator_4/data/repositories/catalog_repository_impl.dart';
import 'package:laborator_4/main.dart';
import 'package:laborator_4/presentation/screens/home_screen.dart';
import 'package:laborator_4/presentation/screens/product_screen.dart';
import 'package:laborator_4/presentation/state/catalog_cubit.dart';

void main() {
  testWidgets('all screens use JSON data and maintain favorites', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 850);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      if (request.method == 'POST') {
        expect(jsonDecode(request.body), {
          'userId': 1,
          'title': 'Sportwear Set',
          'body': 'Coral, L',
          'productId': 'p003',
          'color': 'Coral',
          'size': 'L',
          'quantity': 1,
        });
        return http.Response('{"id":101}', 201);
      }
      return http.Response(
        File('test/fixtures/gemstore.json').readAsStringSync(),
        200,
      );
    });
    final repository = CatalogRepositoryImpl(CatalogRemoteDataSource(client));
    final catalog = await repository.load();
    expect(catalog.products, hasLength(8));
    expect(
      catalog.products.firstWhere((p) => p.id == 'p003').reviews,
      hasLength(2),
    );
    for (final product in catalog.products) {
      expect(
        catalog.categories.any((category) => category.id == product.categoryId),
        isTrue,
      );
      expect(File(product.image.asset).existsSync(), isTrue);
      expect(product.sizeAvailability[product.selectedSize], isTrue);
      for (final id in product.similarProductIds) {
        expect(catalog.products.any((product) => product.id == id), isTrue);
      }
    }

    await tester.pumpWidget(GemStoreApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('GemStore'), findsOneWidget);
    expect(find.text('Autumn Collection 2021'), findsOneWidget);
    expect(find.text('Turtleneck Sweater'), findsOneWidget);

    await tester.tap(find.byTooltip('Search and filters'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sportwear');
    await tester.pumpAndSettle();
    expect(find.text('Sportwear Set'), findsOneWidget);
    await tester.tap(find.text('Sportwear Set'));
    await tester.pumpAndSettle();

    expect(find.text('\$ 80.00'), findsOneWidget);
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Coral'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add To Cart'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sportwear Set added to demo cart (Coral, L). ID: 101'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No products found.'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high').last);
    await tester.pumpAndSettle();
    final cubit = tester.element(find.byType(HomeScreen)).read<CatalogCubit>();
    expect(cubit.state.products.first.id, 'p004');
    await tester.tap(find.text('Men').first);
    await tester.pumpAndSettle();
    expect(find.text('No products found.'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'turtleneck');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turtleneck Sweater'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ProductScreen>(find.byType(ProductScreen)).product.id,
      'p001',
    );
    expect(find.text('\$ 39.99'), findsOneWidget);
    expect(find.text('No reviews yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
