import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_model.dart';
import 'features/auth/auth_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarBase64 = await prefs.getString('avatarImageBase64');
  // Developer-only runtime override. kDebugMode is a const, so in a release
  // build this read (and the Settings tile that writes it) is compiled out.
  final devHost = kDebugMode
      ? await prefs.getString(SettingsModel.devHostKey)
      : null;

  const secureStore = SecureStore();
  final token = await secureStore.readToken();

  // Composition root: the build-time Env decides which repository the app gets.
  final UserRepository repository = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient.production(secureStore, host: devHost ?? Env.host),
          UsersCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarBase64: avatarBase64,
            devHost: devHost,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, token: token),
        ),
        ChangeNotifierProvider(create: (_) => UsersModel(repository)..load()),
      ],
      child: const App(),
    ),
  );
}
