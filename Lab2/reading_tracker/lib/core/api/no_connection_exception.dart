part of 'api_exception.dart';

final class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message = 'No internet connection or request timed out.',
  ]);
}
