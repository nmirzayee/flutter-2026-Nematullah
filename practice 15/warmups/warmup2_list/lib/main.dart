// Warm-up 2 — a list from a fake repository that fails on demand.
// Plan (first two minutes):
//   1. Item + ItemRepository interface + FakeItemRepository(failNext, empty).
//   2. Sealed ListState: Loading / Failed / Empty / Loaded.
//   3. ItemsModel(ChangeNotifier) takes the repository through its constructor
//      and owns the async work, so no widget needs `mounted`.
//   4. One switch in build — four branches; Retry calls model.load().
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------- data ----------
class Item {
  const Item(this.id, this.title);
  final int id;
  final String title;
}

abstract interface class ItemRepository {
  Future<List<Item>> fetchItems();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({this.failNext = false, this.empty = false,
      this.delay = const Duration(milliseconds: 600)});

  bool failNext;
  bool empty;
  final Duration delay;

  @override
  Future<List<Item>> fetchItems() async {
    await Future<void>.delayed(delay);
    if (failNext) {
      failNext = false; // fail once, so Retry succeeds
      throw Exception('Network unreachable');
    }
    if (empty) return const [];
    return List.generate(20, (i) => Item(i + 1, 'Movie night #${i + 1}'));
  }
}

// ---------- state ----------
sealed class ListState {
  const ListState();
}

class Loading extends ListState {
  const Loading();
}

class Failed extends ListState {
  const Failed(this.message);
  final String message;
}

class Empty extends ListState {
  const Empty();
}

class Loaded extends ListState {
  const Loaded(this.items);
  final List<Item> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemRepository _repository;
  ListState _state = const Loading();
  ListState get state => _state;
  bool _disposed = false;

  Future<void> load() async {
    _set(const Loading());
    try {
      final items = await _repository.fetchItems();
      _set(items.isEmpty ? const Empty() : Loaded(items));
    } catch (e) {
      _set(Failed(e.toString()));
    }
  }

  void _set(ListState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

// ---------- UI ----------
void main() {
  final repository = FakeItemRepository(failNext: true);
  runApp(
    ChangeNotifierProvider(
      create: (_) => ItemsModel(repository)..load(),
      child: ListApp(repository: repository),
    ),
  );
}

class ListApp extends StatelessWidget {
  const ListApp({super.key, required this.repository});
  final FakeItemRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: ItemsScreen(repository: repository),
    );
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key, required this.repository});
  final FakeItemRepository repository;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (choice) {
              repository.failNext = choice == 'fail';
              repository.empty = choice == 'empty';
              context.read<ItemsModel>().load();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fail', child: Text('Reload — fail')),
              PopupMenuItem(value: 'empty', child: Text('Reload — empty')),
              PopupMenuItem(value: 'data', child: Text('Reload — data')),
            ],
          ),
        ],
      ),
      body: switch (state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<ItemsModel>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        Empty() => const Center(child: Text('Nothing here yet')),
        Loaded(:final items) => RefreshIndicator(
            onRefresh: () => context.read<ItemsModel>().load(),
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => ListTile(
                key: ValueKey(items[i].id),
                leading: CircleAvatar(child: Text('${items[i].id}')),
                title: Text(items[i].title),
              ),
            ),
          ),
      },
    );
  }
}
