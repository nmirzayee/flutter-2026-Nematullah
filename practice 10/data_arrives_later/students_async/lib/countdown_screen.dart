import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Countdown')),
      body: Column(
        children: [
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Version A')),
              ButtonSegment(value: 1, label: Text('Version B')),
            ],
            selected: {_version},
            onSelectionChanged: (selection) {
              setState(() {
                _version = selection.first;
              });
            },
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _version == 0
                ? const _CountdownWithBuilder()
                : const _CountdownWithSubscription(),
          ),
        ],
      ),
    );
  }
}

// Version A: StreamBuilder manages its stream subscription.
class _CountdownWithBuilder extends StatefulWidget {
  const _CountdownWithBuilder();

  @override
  State<_CountdownWithBuilder> createState() => _CountdownWithBuilderState();
}

class _CountdownWithBuilderState extends State<_CountdownWithBuilder> {
  late final Stream<int> _stream = countdown(10);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _stream,
      builder: (context, snapshot) {
        return Center(
          child: Text(
            '${snapshot.data ?? 10}',
            style: Theme.of(context).textTheme.displayLarge,
          ),
        );
      },
    );
  }
}

// Version B: We own the subscription and must cancel it in dispose().
class _CountdownWithSubscription extends StatefulWidget {
  const _CountdownWithSubscription();

  @override
  State<_CountdownWithSubscription> createState() =>
      _CountdownWithSubscriptionState();
}

class _CountdownWithSubscriptionState
    extends State<_CountdownWithSubscription> {
  int _left = 10;
  late StreamSubscription<int> _sub;

  @override
  void initState() {
    super.initState();
    _sub = countdown(10).listen((i) {
      if (!mounted) return;
      setState(() {
        _left = i;
      });
    });
  }

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('$_left', style: Theme.of(context).textTheme.displayLarge),
    );
  }
}
