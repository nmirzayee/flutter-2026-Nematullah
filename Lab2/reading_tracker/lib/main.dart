import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/config/app_routes.dart';
import 'core/env.dart';
import 'core/storage/flutter_secure_store.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/catalogue/data/catalogue_cache.dart';
import 'features/catalogue/data/fake_open_library_repository.dart';
import 'features/catalogue/data/file_catalogue_cache.dart';
import 'features/catalogue/data/http_open_library_repository.dart';
import 'features/catalogue/data/memory_catalogue_cache.dart';
import 'features/catalogue/data/open_library_repository.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/collection/data/collection_repository.dart';
import 'features/collection/data/fake_collection_repository.dart';
import 'features/collection/data/http_collection_repository.dart';
import 'features/collection/state/collection_notifier.dart';
import 'features/home/screens/home_screen.dart';
import 'features/settings/data/file_profile_photo_store.dart';
import 'features/settings/data/profile_photo_store.dart';
import 'features/settings/data/web_profile_photo_store.dart';
import 'features/settings/screens/about_screen.dart';
import 'features/settings/state/settings_notifier.dart';

/// The composition root (R19): the only file that names an Http... or a
/// Fake... class. --dart-define=USE_FAKES=true runs the app with no network.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read before runApp, so the first frame has the right theme (R20).
  final preferences = await SharedPreferences.getInstance();
  final settings = SettingsNotifier(preferences);

  final secureStore = FlutterSecureStore();

  // The web has no documents directory (the photo becomes a data: URL there);
  // everything else keeps user data in getApplicationDocumentsDirectory(),
  // never in the temporary directory (R32).
  final Directory? documents = kIsWeb
      ? null
      : await getApplicationDocumentsDirectory();

  final CatalogueCache catalogueCache = documents == null
      ? MemoryCatalogueCache()
      : FileCatalogueCache(documents);
  final ProfilePhotoStore photoStore = documents == null
      ? WebProfilePhotoStore()
      : FileProfilePhotoStore(documents);

  final AuthRepository authRepository;
  final OpenLibraryRepository catalogueRepository;
  final CollectionRepository collectionRepository;

  if (Env.useFakes) {
    const delay = Duration(milliseconds: 400);
    authRepository = FakeAuthRepository(secureStore, delay: delay);
    catalogueRepository = FakeOpenLibraryRepository(delay: delay);
    collectionRepository = FakeCollectionRepository.demo(delay: delay);
  } else {
    authRepository = HttpAuthRepository(
      ApiClient.create(host: Env.authHost, secureStore: secureStore),
      secureStore,
    );
    catalogueRepository = HttpOpenLibraryRepository(
      ApiClient.create(host: Env.catalogueHost, secureStore: secureStore),
      catalogueCache,
    );
    collectionRepository = HttpCollectionRepository(
      ApiClient.create(host: Env.host, secureStore: secureStore),
      basePath: Env.apiBasePath,
    );
  }

  final auth = AuthNotifier(authRepository);
  await auth.initialize();

  runApp(
    MultiProvider(
      providers: [
        Provider<OpenLibraryRepository>.value(value: catalogueRepository),
        Provider<ProfilePhotoStore>.value(value: photoStore),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(catalogueRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionNotifier(
            collectionRepository,
            initialFilter: settings.defaultFilter,
          ),
        ),
      ],
      child: ReadingTrackerApp(startSignedIn: auth.isAuthenticated),
    ),
  );
}

class ReadingTrackerApp extends StatelessWidget {
  const ReadingTrackerApp({super.key, required this.startSignedIn});

  /// The first screen depends on the stored token (R28).
  final bool startSignedIn;

  static const Color _seed = Color(0xFF426B5A);

  @override
  Widget build(BuildContext context) {
    // select: only a dark-mode change rebuilds MaterialApp, not a change of
    // the default filter or the photo (R18).
    final isDarkMode = context.select<SettingsNotifier, bool>(
      (settings) => settings.isDarkMode,
    );

    return MaterialApp(
      title: 'Reading Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: _seed, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: _seed,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      initialRoute: startSignedIn ? AppRoutes.home : AppRoutes.login,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.about: (_) => const AboutScreen(),
      },
    );
  }
}
