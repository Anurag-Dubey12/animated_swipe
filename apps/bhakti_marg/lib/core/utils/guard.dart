import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../error/exceptions.dart';
import '../error/failures.dart';
import 'typedefs.dart';

/// Runs [body] and maps thrown exceptions into [Failure]s.
ResultFuture<T> guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } on CacheException catch (e) {
    return Left(CacheFailure(e.message));
  } on AuthException catch (e) {
    return Left(AuthFailure(e.message));
  } on BackendUnavailableException {
    return const Left(NetworkFailure());
  } catch (e, s) {
    debugPrint('Unexpected error: $e\n$s');
    return Left(UnexpectedFailure(e.toString()));
  }
}
