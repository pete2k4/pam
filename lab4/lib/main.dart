import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'data/data_sources/catalog_remote_data_source.dart';
import 'data/repositories/catalog_repository_impl.dart';
import 'domain/repositories/catalog_repository.dart';
import 'domain/use_cases/catalog_use_cases.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/state/catalog_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const GemStoreApp());
}

class GemStoreApp extends StatelessWidget {
  const GemStoreApp({this.client, super.key});
  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1D1F22);
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<http.Client>(
          create: (_) => client ?? http.Client(),
          dispose: (client) => client.close(),
        ),
        RepositoryProvider<CatalogRepository>(
          create: (context) => CatalogRepositoryImpl(
            CatalogRemoteDataSource(context.read<http.Client>()),
          ),
        ),
        RepositoryProvider(
          create: (context) => AddToCart(context.read<CatalogRepository>()),
        ),
      ],
      child: BlocProvider(
        create: (context) =>
            CatalogCubit(GetCatalog(context.read<CatalogRepository>())),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GemStore',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.white,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF508A7B),
              surface: Colors.white,
            ),
            textTheme: Theme.of(context).textTheme
                .apply(bodyColor: ink, displayColor: ink, fontFamily: 'Arial'),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
