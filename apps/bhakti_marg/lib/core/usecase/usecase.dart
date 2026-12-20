import 'package:equatable/equatable.dart';

import '../utils/typedefs.dart';

/// Base contract for every use case in the domain layer.
abstract interface class UseCase<T, Params> {
  ResultFuture<T> call(Params params);
}

/// Use cases that expose a reactive stream instead of a single value.
abstract interface class StreamUseCase<T, Params> {
  Stream<T> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();
  @override
  List<Object?> get props => const [];
}
