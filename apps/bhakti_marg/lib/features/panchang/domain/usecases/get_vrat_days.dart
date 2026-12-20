import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/panchang.dart';
import '../repositories/panchang_repository.dart';

class GetVratDays implements UseCase<List<VratDay>, ({DateTime from, DateTime to, PanchangLocation location})> {
  const GetVratDays(this._repository);
  final PanchangRepository _repository;

  @override
  ResultFuture<List<VratDay>> call(({DateTime from, DateTime to, PanchangLocation location}) p) =>
      _repository.getVratDays(p.from, p.to, p.location);
}
