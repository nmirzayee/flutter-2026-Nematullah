import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/settings_model.dart';
import 'users_model.dart';
import 'user_detail_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final cities = model.items.map((u) => u.address.city).toSet().toList()..sort();
    final visibleUsers = settings.city == null
        ? model.items
        : model.items.where((u) => u.address.city == settings.city).toList();

    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (model.error != null && model.items.isEmpty) {
      return _ErrorView(
        message: model.error is NoConnectionException
            ? 'No internet connection and no saved users are available yet.'
            : 'Could not load users: ${model.error}',
        onRetry: model.load,
      );
    }

    return Column(
      children: [
        if (model.fromCache)
          MaterialBanner(
            content: const Text('Saved data · no connection'),
            leading: const Icon(Icons.cloud_off),
            actions: [
              TextButton(
                onPressed: model.loading ? null : model.load,
                child: const Text('Retry'),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  value: settings.city,
                  decoration: const InputDecoration(
                    labelText: 'Filter by city',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All cities')),
                    ...cities.map((city) => DropdownMenuItem<String?>(value: city, child: Text(city))),
                  ],
                  onChanged: (value) => context.read<SettingsModel>().setCity(value),
                ),
              ),
              IconButton(
                tooltip: 'Refresh users',
                onPressed: model.loading ? null : model.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        if (model.loading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: model.load,
            child: visibleUsers.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 180),
                      Center(child: Text('No users match this city.')),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: visibleUsers.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final user = visibleUsers[index];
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
                  ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 52),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
