part of 'api_exception.dart';

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([
    super.message = 'You are not authorized to perform this action.',
  ]);
}
