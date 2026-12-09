part 'no_connection_exception.dart';
part 'unauthorized_exception.dart';
part 'not_found_exception.dart';
part 'client_request_exception.dart';
part 'server_exception.dart';
part 'bad_response_exception.dart';

/// Every failure the app can show (R6). Screens switch on it exhaustively,
/// without a default branch, so a new subclass does not compile until every
/// screen handles it.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}
