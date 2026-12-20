import 'package:clock/clock.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/puja_record.dart';
import '../repositories/puja_repository.dart';

class CompletePuja implements UseCase<void, PujaRecord> {
  const CompletePuja(this._repo);
  final PujaRepository _repo;
  @override
  ResultFuture<void> call(PujaRecord record) => _repo.saveRecord(record);
}

class GetPujaStats implements UseCase<PujaStats, NoParams> {
  const GetPujaStats(this._repo);
  final PujaRepository _repo;
  @override
  ResultFuture<PujaStats> call(NoParams params) async =>
      (await _repo.getRecords()).map((r) => PujaStats.from(r, clock.now()));
}
