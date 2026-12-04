part of 'api_exception.dart';

/// The remote server returned a 5xx response.
class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}
