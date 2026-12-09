part of 'api_exception.dart';

final class BadResponseException extends ApiException {
  const BadResponseException([
    super.message = 'The server returned an invalid response.',
  ]);
}
