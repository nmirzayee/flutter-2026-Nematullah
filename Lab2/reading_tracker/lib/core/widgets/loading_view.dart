import 'package:material_ui/material_ui.dart';

/// Loading state shared by both lists (R21). Scrollable so that
/// RefreshIndicator still works.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 220),
        Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
