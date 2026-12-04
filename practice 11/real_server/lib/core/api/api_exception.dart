sealed class ApiException implements Exception {
  const ApiException();
}

/// No response arrived: the device is offline or the request timed out.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

/// The remote server returned a 5xx response.
class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

/// The requested resource does not exist.
class NotFoundException extends ApiException {
  const NotFoundException();
}

/// The server requires authentication.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

/// The response body was not valid JSON or did not match our model.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;

  @override
  String toString() => 'Bad response${detail == null ? '' : ': $detail'}';
}
