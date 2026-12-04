import 'package:flutter/material.dart';

class UsersEmptyView extends StatelessWidget {
  const UsersEmptyView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: Text('No users match this city.')),
        ],
      );
}
