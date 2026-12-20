import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/prayer_repository.dart';

class PaathParams extends Equatable {
  const PaathParams(this.prayerId, this.day);
  final String prayerId;
  final DateTime day;
  @override
  List<Object?> get props => [prayerId, day];
}

class GetPaathCount implements UseCase<int, PaathParams> {
  const GetPaathCount(this._repository);
  final PrayerRepository _repository;

  @override
  ResultFuture<int> call(PaathParams p) => _repository.paathCount(p.prayerId, p.day);
}

class RecordPaath implements UseCase<int, PaathParams> {
  const RecordPaath(this._repository);
  final PrayerRepository _repository;

  @override
  ResultFuture<int> call(PaathParams p) => _repository.recordPaath(p.prayerId, p.day);
}
