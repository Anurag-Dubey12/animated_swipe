/// Exceptions thrown by the data layer. Repositories translate them into
/// [Failure]s so the domain and presentation layers never see raw errors.
class ServerException implements Exception {
  const ServerException([this.message = 'Server error']);
  final String message;
  @override
  String toString() => 'ServerException: $message';
}

class CacheException implements Exception {
  const CacheException([this.message = 'Cache error']);
  final String message;
  @override
  String toString() => 'CacheException: $message';
}

class AuthException implements Exception {
  const AuthException([this.message = 'Authentication error']);
  final String message;
  @override
  String toString() => 'AuthException: $message';
}

class BackendUnavailableException implements Exception {
  const BackendUnavailableException();
}
