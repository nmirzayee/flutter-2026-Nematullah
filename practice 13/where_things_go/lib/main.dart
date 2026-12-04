import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_model.dart';
import 'features/auth/auth_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarBase64 = await prefs.getString('avatarImageBase64');

  const secureStore = SecureStore();
  final token = await secureStore.readToken();

  final api = ApiClient.production(secureStore);
  final UserRepository repository = HttpUserRepository(api, UsersCache());
  // import 'features/users/fake_user_repository.dart'; then swap the line above for:
  // final UserRepository repository = FakeUserRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarBase64: avatarBase64,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, token: token),
        ),
        ChangeNotifierProvider(
          create: (_) => UsersModel(repository)..load(),
        ),
      ],
      child: const App(),
    ),
  );
}
