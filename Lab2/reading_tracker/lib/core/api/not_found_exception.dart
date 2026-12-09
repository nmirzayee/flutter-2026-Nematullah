part of 'api_exception.dart';

final class NotFoundException extends ApiException {
  const NotFoundException([
    super.message = 'The requested resource was not found.',
  ]);
}
