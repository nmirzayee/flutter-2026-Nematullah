part of 'api_exception.dart';

final class ServerException extends ApiException {
  const ServerException({required this.statusCode, required String message})
    : super(message);

  final int statusCode;
}
