// Validation rules as plain functions: no BuildContext, testable with `test`.
// Each returns null when valid, or the message to show under the field.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter your email';
  if (!_emailPattern.hasMatch(v)) return 'That is not an email address';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Enter a password';
  if (v.length < 8) return 'At least 8 characters';
  if (!v.contains(RegExp(r'\d'))) return 'Add at least one digit';
  return null;
}
