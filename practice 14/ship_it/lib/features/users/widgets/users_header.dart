import 'package:material_ui/material_ui.dart';

/// The users page's existing header is hosted by MainShell's app bar.
/// This small widget keeps the header presentation independently reusable.
class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  const UsersHeader({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) =>
      AppBar(title: Text(title), actions: actions);
}
