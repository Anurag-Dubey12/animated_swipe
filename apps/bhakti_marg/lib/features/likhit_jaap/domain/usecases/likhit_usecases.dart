import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/likhit_naam.dart';
import '../repositories/likhit_repository.dart';

class GetLikhitStats implements UseCase<LikhitStats, NoParams> {
  const GetLikhitStats(this._repo);
  final LikhitRepository _repo;
  @override
  ResultFuture<LikhitStats> call(NoParams params) => _repo.getStats();
}

class WriteNaamParams extends Equatable {
  const WriteNaamParams(this.naamId, this.day);
  final String naamId;
  final DateTime day;
  @override
  List<Object?> get props => [naamId, day];
}

class WriteNaam implements UseCase<LikhitStats, WriteNaamParams> {
  const WriteNaam(this._repo);
  final LikhitRepository _repo;
  @override
  ResultFuture<LikhitStats> call(WriteNaamParams p) => _repo.write(naamId: p.naamId, day: p.day);
}
