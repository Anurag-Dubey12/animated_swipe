import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/panchang.dart';
import '../repositories/panchang_repository.dart';

class GetPanchang implements UseCase<Panchang, ({DateTime date, PanchangLocation location})> {
  const GetPanchang(this._repository);
  final PanchangRepository _repository;

  @override
  ResultFuture<Panchang> call(({DateTime date, PanchangLocation location}) p) =>
      _repository.getPanchang(p.date, p.location);
}
