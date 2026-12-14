/// Base exception used across the app instead of leaking package exceptions.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Check your internet connection.',
    Object? cause,
  ]) : super(cause: cause);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = 'The request timed out.'])
    : super();
}

class ServerException extends AppException {
  const ServerException(
    this.statusCode, [
    super.message = 'The service is unavailable.',
  ]) : super();

  final int? statusCode;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Please sign in again.'])
    : super();
}

class RateLimitException extends AppException {
  const RateLimitException(
    this.retryAfter, [
    super.message = 'Too many requests. Please try again shortly.',
  ]) : super();

  final Duration? retryAfter;
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Nothing was found.']) : super();
}

class ParseException extends AppException {
  const ParseException([
    super.message = 'The server returned unexpected data.',
    Object? cause,
  ]) : super(cause: cause);
}

class AiException extends AppException {
  const AiException([
    super.message = 'AI guidance is temporarily unavailable.',
    Object? cause,
  ]) : super(cause: cause);
}

class ValidationException extends AppException {
  const ValidationException([
    super.message = 'Please check the entered values.',
  ]) : super();
}

class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong.',
    Object? cause,
  ]) : super(cause: cause);
}
