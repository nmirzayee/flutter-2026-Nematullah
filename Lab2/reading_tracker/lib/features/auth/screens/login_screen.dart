import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/env.dart';
import '../../../core/widgets/submit_button.dart';
import '../state/auth_notifier.dart';
import '../widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final success = await context.read<AuthNotifier>().signIn(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted || !success) return;

    unawaited(Navigator.of(context).pushReplacementNamed(AppRoutes.home));
  }

  String _errorText(ApiException error) {
    return switch (error) {
      NoConnectionException() => 'No connection. Check the network.',
      UnauthorizedException() => 'The server refused the sign-in.',
      NotFoundException() => 'The sign-in service was not found.',
      ClientRequestException(:final message) => message,
      ServerException(:final statusCode) => 'Server error ($statusCode).',
      BadResponseException() => 'The server sent an unexpected answer.',
    };
  }

  String? _validateUsername(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your username.';
    if (text.length < 3) return 'At least 3 characters.';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password.';
    if (value.length < 4) return 'At least 4 characters.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final error = auth.error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LoginHeader(),
                    const SizedBox(height: 32),
                    _usernameField(),
                    const SizedBox(height: 16),
                    _passwordField(),
                    const SizedBox(height: 24),
                    SubmitButton(
                      label: 'Sign in',
                      inFlight: auth.isSigningIn,
                      onPressed: _signIn,
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorText(error),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      Env.useFakes
                          ? 'Demo: nematullah / Nematullah2026 or '
                                'tamana / Tamana2026'
                          : 'Demo: emilys / emilyspass or '
                                'michaelw / michaelwpass',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _usernameField() {
    return TextFormField(
      controller: _usernameController,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Username',
        prefixIcon: Icon(Icons.person_outline),
        border: OutlineInputBorder(),
      ),
      validator: _validateUsername,
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      onFieldSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _obscurePassword ? 'Show password' : 'Hide password',
          onPressed: () {
            setState(() => _obscurePassword = !_obscurePassword);
          },
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: _validatePassword,
    );
  }
}
