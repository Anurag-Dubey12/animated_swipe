import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/deity.dart';
import '../repositories/deity_repository.dart';

class GetDeityById implements UseCase<Deity, String> {
  const GetDeityById(this._repository);
  final DeityRepository _repository;

  @override
  ResultFuture<Deity> call(String id) => _repository.getDeity(id);
}
