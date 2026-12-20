import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/deity.dart';
import '../repositories/deity_repository.dart';

class GetDeities implements UseCase<List<Deity>, NoParams> {
  const GetDeities(this._repository);
  final DeityRepository _repository;

  @override
  ResultFuture<List<Deity>> call(NoParams params) => _repository.getDeities();
}
