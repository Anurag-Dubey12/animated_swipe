import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/prayer.dart';
import '../repositories/prayer_repository.dart';

class PrayerFilter extends Equatable {
  const PrayerFilter({this.type, this.deityId});
  final PrayerType? type;
  final String? deityId;
  @override
  List<Object?> get props => [type, deityId];
}

class GetPrayers implements UseCase<List<Prayer>, PrayerFilter> {
  const GetPrayers(this._repository);
  final PrayerRepository _repository;

  @override
  ResultFuture<List<Prayer>> call(PrayerFilter params) =>
      _repository.getPrayers(type: params.type, deityId: params.deityId);
}
