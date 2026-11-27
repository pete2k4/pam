import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laborator_4/data/data_sources/catalog_remote_data_source.dart';
import 'package:laborator_4/data/repositories/catalog_repository_impl.dart';
import 'package:laborator_4/domain/entities/cart_item.dart';
import 'package:laborator_4/domain/repositories/catalog_repository.dart';
import 'package:laborator_4/main.dart';

String catalogJson() => File('test/fixtures/gemstore.json').readAsStringSync();

void main() {
  testWidgets(
    'offline launch and refresh block the catalog until Retry succeeds',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 850);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var online = false;
      var gets = 0;
      final client = MockClient((request) async {
        gets++;
        expect(request.method, 'GET');
        expect(request.url.host, 'api.github.com');
        expect(request.headers['accept'], 'application/vnd.github.raw+json');
        expect(request.headers['cache-control'], contains('no-store'));
        if (!online) throw http.ClientException('offline');
        return http.Response(catalogJson(), 200);
      });
      await tester.pumpWidget(GemStoreApp(client: client));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Could not load the catalog.'), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.text('Turtleneck Sweater'), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(gets, 2);
      expect(find.textContaining('No internet connection'), findsOneWidget);

      online = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Autumn Collection 2021'), findsOneWidget);
      await tester.tap(find.byTooltip('Search and filters'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'turtleneck');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add to favorites').first);
      await tester.pumpAndSettle();
      online = false;
      await tester.tap(find.text('Refresh catalog'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.text('Turtleneck Sweater'), findsNothing);

      online = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Turtleneck Sweater'), findsOneWidget);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'turtleneck',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'offline cart shows Retry and never confirms a failed submission',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 850);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<http.Response>();
      var posts = 0;
      final client = MockClient((request) async {
        if (request.method == 'GET') return http.Response(catalogJson(), 200);
        posts++;
        expect(jsonDecode(request.body)['productId'], 'p003');
        return posts == 1 ? pending.future : http.Response('{"id":101}', 201);
      });
      await tester.pumpWidget(GemStoreApp(client: client));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search and filters'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'sportwear');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sportwear Set'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add To Cart'));
      await tester.pump();
      expect(find.text('Adding…'), findsOneWidget);
      await tester.tap(find.text('Adding…'));
      await tester.pump();
      expect(posts, 1);
      pending.completeError(http.ClientException('offline'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.textContaining('added to demo cart'), findsNothing);
      expect(find.text('Add To Cart'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(posts, 2);
      expect(find.textContaining('added to demo cart'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('pull to refresh performs another HTTP request', (tester) async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      return http.Response(catalogJson(), 200);
    });
    await tester.pumpWidget(GemStoreApp(client: client));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('GemStore'), findsOneWidget);
  });

  test('HTTP errors, malformed JSON, invalid schema, timeout and offline are handled', () async {
    final handlers = <Future<http.Response> Function(http.Request)>[
      (_) async => http.Response('Server failure', 503),
      (_) async => http.Response('not JSON', 200),
      (_) async => http.Response('{}', 200),
      (_) async => throw TimeoutException('slow'),
      (_) async => throw http.ClientException('offline'),
    ];
    for (final handler in handlers) {
      final client = MockClient(handler);
      addTearDown(client.close);
      final repository = CatalogRepositoryImpl(CatalogRemoteDataSource(client));
      await expectLater(repository.load(), throwsA(isA<CatalogException>()));
      await expectLater(
        repository.addToCart(
          const CartItem(
            productId: 'p003',
            name: 'Sportwear Set',
            color: 'Beige',
            size: 'L',
          ),
        ),
        throwsA(isA<CatalogException>()),
      );
    }
  });

  testWidgets('valid empty API response shows Empty, not Error', (
    tester,
  ) async {
    final json = jsonDecode(catalogJson()) as Map<String, dynamic>;
    json['products'] = [];
    final client = MockClient(
      (_) async => http.Response(jsonEncode(json), 200),
    );
    await tester.pumpWidget(GemStoreApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('No products found.'), findsOneWidget);
    expect(find.text('Could not load the catalog.'), findsNothing);
  });
}
