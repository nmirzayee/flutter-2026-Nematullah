import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/settings_model.dart';
import 'user.dart';
import 'users_model.dart';
import 'user_detail_screen.dart';
import 'widgets/users_empty_view.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_filter_bar.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final cities = model.items.map((user) => user.address.city).toSet().toList()
      ..sort();
    final visibleUsers = settings.city == null
        ? model.items
        : model.items
              .where((user) => user.address.city == settings.city)
              .toList();

    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (model.error != null && model.items.isEmpty) {
      return UsersErrorView(
        message: model.error is NoConnectionException
            ? 'No connection'
            : 'Could not load users: ${model.error}',
        onRetry: model.load,
      );
    }

    return Column(
      children: [
        if (model.fromCache) _offlineBanner(model),
        UsersFilterBar(
          city: settings.city,
          cities: cities,
          loading: model.loading,
          onCityChanged: context.read<SettingsModel>().setCity,
          onRefresh: model.load,
        ),
        if (model.loading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: model.load,
            child: visibleUsers.isEmpty
                ? const UsersEmptyView()
                : _userList(context, visibleUsers),
          ),
        ),
      ],
    );
  }

  Widget _offlineBanner(UsersModel model) => MaterialBanner(
    content: const Text('Saved data · no connection'),
    leading: const Icon(Icons.cloud_off),
    actions: [
      TextButton(
        onPressed: model.loading ? null : model.load,
        child: const Text('Retry'),
      ),
    ],
  );

  Widget _userList(BuildContext context, List<User> users) =>
      ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            leading: CircleAvatar(
              child: Text(user.name.isEmpty ? '?' : user.name[0]),
            ),
            title: Text(user.name),
            subtitle: Text('${user.email}\n${user.address.city}'),
            isThreeLine: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserDetailScreen(user: user),
              ),
            ),
          );
        },
      );
}
