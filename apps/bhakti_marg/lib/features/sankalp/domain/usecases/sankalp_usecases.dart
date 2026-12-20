import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/sankalp.dart';
import '../repositories/sankalp_repository.dart';

class WatchSankalps implements StreamUseCase<List<Sankalp>, NoParams> {
  const WatchSankalps(this._repo);
  final SankalpRepository _repo;
  @override
  Stream<List<Sankalp>> call(NoParams params) => _repo.watch();
}

class GetSankalps implements UseCase<List<Sankalp>, NoParams> {
  const GetSankalps(this._repo);
  final SankalpRepository _repo;
  @override
  ResultFuture<List<Sankalp>> call(NoParams params) => _repo.getAll();
}

class SaveSankalp implements UseCase<void, Sankalp> {
  const SaveSankalp(this._repo);
  final SankalpRepository _repo;
  @override
  ResultFuture<void> call(Sankalp params) => _repo.save(params);
}

class DeleteSankalp implements UseCase<void, String> {
  const DeleteSankalp(this._repo);
  final SankalpRepository _repo;
  @override
  ResultFuture<void> call(String params) => _repo.delete(params);
}

class SankalpProgress extends Equatable {
  const SankalpProgress({required this.kind, required this.refId, required this.amount, required this.day});
  final SankalpKind kind;
  final String refId;
  final int amount;
  final DateTime day;
  @override
  List<Object?> get props => [kind, refId, amount, day];
}

/// Called by jaap, likhit jaap and prayer screens; keeps those features
/// unaware of how vows are stored.
class RecordSankalpProgress implements UseCase<List<Sankalp>, SankalpProgress> {
  const RecordSankalpProgress(this._repo);
  final SankalpRepository _repo;
  @override
  ResultFuture<List<Sankalp>> call(SankalpProgress p) =>
      _repo.recordProgress(kind: p.kind, refId: p.refId, amount: p.amount, day: p.day);
}
