part of 'api_exception.dart';

final class ClientRequestException extends ApiException {
  const ClientRequestException({
    required this.statusCode,
    required String message,
  }) : super(message);

  final int statusCode;
}
