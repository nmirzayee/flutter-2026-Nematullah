import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarPath = await prefs.getString('avatarPath');
  const secure = SecureStore();
  final token = await secure.readToken();
  final api = ApiClient(http.Client(), secure);
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => SettingsModel(prefs, dark: dark, city: city, avatarPath: avatarPath)),
    ChangeNotifierProvider(create: (_) => AuthModel(secure, token: token)),
    ChangeNotifierProvider(create: (_) {
      final model = UsersModel(UserRepository(api, UsersCache()));
      unawaited(model.load());
      return model;
    }),
  ], child: const PracticeApp()));
}

class SecureStore {
  const SecureStore();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  Future<void> saveToken(String value) => _storage.write(key: 'authToken', value: value);
  Future<String?> readToken() => _storage.read(key: 'authToken');
  Future<void> clear() => _storage.delete(key: 'authToken');
}

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required bool dark, required String? city, required String? avatarPath})
      : _dark = dark, _city = city, _avatarPath = avatarPath;
  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _avatarPath;
  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners(); // UI changes before the asynchronous disk write.
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();
    if (value == null || value.isEmpty) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setAvatarPath(String value) async {
    _avatarPath = value;
    notifyListeners();
    await _prefs.setString('avatarPath', value);
  }
}

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? token}) : _token = token;
  final SecureStore _store;
  String? _token;
  bool busy = false;
  String? error;
  bool get signedIn => _token?.isNotEmpty ?? false;

  Future<void> login(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (!email.contains('@') || password.length < 8) {
        error = 'Enter a valid email and a password of at least 8 characters.';
      } else {
        await Future<void>.delayed(const Duration(seconds: 1));
        final value = 'tok_${email.hashCode}'; // Fake classroom token, not real authentication.
        await _store.saveToken(value);
        _token = value;
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No internet connection.');
}

class ApiClient {
  ApiClient(this._client, this._store);
  final http.Client _client;
  final SecureStore _store;

  Future<http.Response> get(Uri uri) async {
    final headers = <String, String>{'Accept': 'application/json'};
    final token = await _store.readToken();
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    try {
      final response = await _client.get(uri, headers: headers).timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) return response;
      throw ApiException('Server returned ${response.statusCode}.');
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }
  void close() => _client.close();
}

class User {
  const User({required this.id, required this.name, required this.username, required this.email,
    required this.phone, required this.website, required this.city});
  final int id;
  final String name, username, email, phone, city;
  final String? website;

  factory User.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    return User(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Unknown',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      website: json['website']?.toString(),
      city: address is Map ? (address['city']?.toString() ?? 'Unknown') : 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'username': username, 'email': email,
    'phone': phone, 'website': website, 'address': {'city': city},
  };
}

class UsersCache {
  Future<File> _usersFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }
  Future<void> save(List<User> users) async {
    final file = await _usersFile();
    await file.writeAsString(jsonEncode([for (final user in users) user.toJson()]), flush: true);
  }
  Future<List<User>?> load() async {
    final file = await _usersFile();
    if (!await file.exists()) return null;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) return null;
    return decoded.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
  }
}

class UsersResult {
  const UsersResult(this.items, this.fromCache);
  final List<User> items;
  final bool fromCache;
}

class UserRepository {
  UserRepository(this._api, this._cache);
  final ApiClient _api;
  final UsersCache _cache;

  Future<UsersResult> getAll() async {
    try {
      final response = await _api.get(Uri.parse('https://jsonplaceholder.typicode.com/users'));
      final data = jsonDecode(response.body);
      if (data is! List) throw const ApiException('Unexpected server response.');
      final fresh = data.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
      await _cache.save(fresh);
      return UsersResult(fresh, false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(saved, true);
    }
  }
  void close() => _api.close();
}

class UsersModel extends ChangeNotifier {
  UsersModel(this._repository);
  final UserRepository _repository;
  List<User> items = const [];
  bool loading = false;
  bool fromCache = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on NoConnectionException {
      error = 'You are offline and there is no saved list yet.';
      fromCache = false;
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Could not load users: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }
}

class PracticeApp extends StatelessWidget {
  const PracticeApp({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Survive a Restart',
      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark), useMaterial3: true),
      home: auth.signedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'student@example.com');
  final _password = TextEditingController(text: 'password123');
  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    return Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420), child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.lock_outline, size: 64), const SizedBox(height: 16),
        Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium),
        const Text('Practice 12 · Fake demo login'), const SizedBox(height: 24),
        TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
          validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password (8+ characters)', border: OutlineInputBorder()),
          validator: (v) => v == null || v.length < 8 ? 'Use at least 8 characters' : null),
        if (auth.error != null) Padding(padding: const EdgeInsets.all(8), child: Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton(
          onPressed: auth.busy ? null : () { if (_form.currentState?.validate() ?? false) context.read<AuthModel>().login(_email.text.trim(), _password.text); },
          child: auth.busy ? const CircularProgressIndicator() : const Text('Log in'))),
        const Text('Demo: student@example.com / password123'),
      ]))))));
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    const pages = [UsersScreen(), ProfileScreen(), SettingsScreen()];
    return Scaffold(
      appBar: AppBar(title: const Text('Survive a Restart'), actions: [IconButton(tooltip: 'Sign out', onPressed: () => context.read<AuthModel>().logout(), icon: const Icon(Icons.logout))]),
      body: pages[index],
      bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (v) => setState(() => index = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
      ]),
    );
  }
}

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final cities = model.items.map((u) => u.city).toSet().toList()..sort();
    final shown = settings.city == null ? model.items : model.items.where((u) => u.city == settings.city).toList();
    return Column(children: [
      if (model.fromCache) MaterialBanner(content: const Text('Saved data · no connection'), leading: const Icon(Icons.cloud_off), actions: [TextButton(onPressed: model.loading ? null : model.load, child: const Text('Retry'))]),
      if (model.loading && model.items.isEmpty) const Expanded(child: Center(child: CircularProgressIndicator()))
      else if (model.error != null && model.items.isEmpty) Expanded(child: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, size: 48), Text(model.error!, textAlign: TextAlign.center), const SizedBox(height: 12), FilledButton(onPressed: model.load, child: const Text('Retry')),
      ]))))
      else ...[
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: DropdownButtonFormField<String?>(value: settings.city,
          decoration: const InputDecoration(labelText: 'Filter by city', border: OutlineInputBorder(), isDense: true),
          items: [const DropdownMenuItem<String?>(value: null, child: Text('All cities')), ...cities.map((c) => DropdownMenuItem<String?>(value: c, child: Text(c)))],
          onChanged: (v) => context.read<SettingsModel>().setCity(v))), IconButton(onPressed: model.loading ? null : model.load, icon: const Icon(Icons.refresh))])),
        Expanded(child: RefreshIndicator(onRefresh: model.load, child: ListView.builder(physics: const AlwaysScrollableScrollPhysics(), itemCount: shown.length, itemBuilder: (context, i) {
          final user = shown[i];
          return ListTile(leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0])), title: Text(user.name), subtitle: Text('${user.email}\n${user.city}'), isThreeLine: true,
            trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserDetailScreen(user: user))));
        }))),
      ],
    ]);
  }
}

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});
  final User user;
  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No app can open this link.')));
  }
  @override
  Widget build(BuildContext context) {
    final phoneDigits = user.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final site = user.website?.trim();
    return Scaffold(appBar: AppBar(title: const Text('User details')), body: ListView(padding: const EdgeInsets.all(20), children: [
      CircleAvatar(radius: 36, child: Text(user.name.isEmpty ? '?' : user.name[0])), const SizedBox(height: 12),
      Center(child: Text(user.name, style: Theme.of(context).textTheme.titleLarge)),
      ListTile(leading: const Icon(Icons.email), title: Text(user.email), onTap: () => _open(context, Uri(scheme: 'mailto', path: user.email))),
      ListTile(leading: const Icon(Icons.phone), title: Text(user.phone), onTap: phoneDigits.isEmpty ? null : () => _open(context, Uri(scheme: 'tel', path: phoneDigits))),
      ListTile(leading: const Icon(Icons.language), title: Text(site ?? 'No website'), onTap: site == null || site.isEmpty ? null : () => _open(context, Uri.parse(site.startsWith('http') ? site : 'https://$site'))),
      if (kDebugMode) OutlinedButton.icon(icon: const Icon(Icons.copy), label: const Text('Copy token (debug only)'), onPressed: () async {
        final value = await const SecureStore().readToken();
        if (!context.mounted || value == null) return;
        await Clipboard.setData(ClipboardData(text: value));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Debug token copied; it was not logged.')));
      }),
    ]));
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker picker = ImagePicker();
  bool busy = false;

  Future<void> chooseGallery() async => _pick(ImageSource.gallery);
  Future<void> takePhoto() async {
    final status = await Permission.camera.request(); // Permission asked only after the tap.
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted:
        await _pick(ImageSource.camera);
        break;
      case PermissionStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera permission denied. Tap again to retry.')));
        break;
      case PermissionStatus.permanentlyDenied:
        await _permissionDialog();
        break;
      case PermissionStatus.restricted:
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera access is restricted by the device.')));
        break;
      case PermissionStatus.limited:
        await _pick(ImageSource.camera);
        break;
      case PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera permission is not fully granted.')));
        break;
    }
  }

  Future<void> _permissionDialog() async {
    final go = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Camera permission is blocked'),
      content: const Text('The operating system will not ask again. Open app settings and allow Camera permission.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Open settings'))],
    ));
    if (!mounted) return;
    if (go == true) await openAppSettings();
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => busy = true);
    try {
      final selected = await picker.pickImage(source: source, maxWidth: 1024, imageQuality: 85);
      if (!mounted) return;
      if (selected == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cancelled. Existing photo was not changed.')));
        return;
      }
      final docs = await getApplicationDocumentsDirectory();
      final saved = File('${docs.path}/avatar.jpg');
      await File(selected.path).copy(saved.path);
      if (!mounted) return;
      await context.read<SettingsModel>().setAvatarPath(saved.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile photo saved.')));
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not get photo: ${e.message ?? 'device error'}')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    final photo = path == null ? null : File(path);
    final exists = photo != null && photo.existsSync();
    return ListView(padding: const EdgeInsets.all(24), children: [
      Center(child: CircleAvatar(radius: 64, backgroundImage: exists ? FileImage(photo) : null, child: exists ? null : const Icon(Icons.person, size: 64))),
      const SizedBox(height: 20), Center(child: Text('Your profile', style: Theme.of(context).textTheme.headlineSmall)),
      const SizedBox(height: 20), FilledButton.icon(onPressed: busy ? null : chooseGallery, icon: const Icon(Icons.photo_library), label: const Text('Choose photo')),
      OutlinedButton.icon(onPressed: busy ? null : takePhoto, icon: const Icon(Icons.camera_alt), label: const Text('Take photo')),
      if (busy) const Center(child: CircularProgressIndicator()),
      const Text('The photo is copied into Documents as avatar.jpg; only its path is saved in preferences.'),
    ]);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SwitchListTile(title: const Text('Dark mode'), subtitle: const Text('Restored before the first frame'), value: settings.dark, onChanged: (v) => settings.setDark(v)),
      ListTile(title: const Text('City filter'), subtitle: Text(settings.city ?? 'All cities'), leading: const Icon(Icons.filter_alt)),
      ListTile(title: const Text('Sign out'), subtitle: const Text('Deletes the secure token'), leading: const Icon(Icons.logout), onTap: () => context.read<AuthModel>().logout()),
      const AboutListTile(icon: Icon(Icons.info_outline), applicationName: 'Survive a Restart', applicationVersion: '1.0.0'),
    ]);
  }
}
