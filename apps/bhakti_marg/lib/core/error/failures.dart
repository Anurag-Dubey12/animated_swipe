import 'package:equatable/equatable.dart';

/// Domain level error representation.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Could not reach the server.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read saved data.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'You appear to be offline.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Sign in failed.']);
}

class AudioFailure extends Failure {
  const AudioFailure([super.message = 'Audio could not be played.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found.']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}
