part of 'api_exception.dart';

/// No response arrived: the device is offline or the request timed out.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}
