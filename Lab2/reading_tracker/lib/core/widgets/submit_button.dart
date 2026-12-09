import 'package:material_ui/material_ui.dart';

/// A button that is disabled and shows a small spinner while its request is
/// in flight (R26).
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.inFlight,
    required this.onPressed,
  });

  final String label;
  final bool inFlight;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: inFlight ? null : onPressed,
        child: inFlight
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }
}
