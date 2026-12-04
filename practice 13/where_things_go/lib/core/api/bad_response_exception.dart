part of 'api_exception.dart';

/// The response body was not valid JSON or did not match our model.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;

  @override
  String toString() => 'Bad response${detail == null ? '' : ': $detail'}';
}
