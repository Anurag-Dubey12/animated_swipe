import 'package:clock/clock.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/jaap_mantra.dart';
import '../entities/jaap_session.dart';
import '../entities/jaap_stats.dart';
import '../repositories/jaap_repository.dart';

class GetJaapMantras implements UseCase<List<JaapMantra>, NoParams> {
  const GetJaapMantras(this._repo);
  final JaapRepository _repo;
  @override
  ResultFuture<List<JaapMantra>> call(NoParams params) => _repo.getMantras();
}

class GetJaapHistory implements UseCase<List<JaapSession>, NoParams> {
  const GetJaapHistory(this._repo);
  final JaapRepository _repo;
  @override
  ResultFuture<List<JaapSession>> call(NoParams params) async =>
      (await _repo.getSessions()).map((list) => [...list]..sort((a, b) => b.startedAt.compareTo(a.startedAt)));
}

class SaveJaapSession implements UseCase<void, JaapSession> {
  const SaveJaapSession(this._repo);
  final JaapRepository _repo;
  @override
  ResultFuture<void> call(JaapSession session) => _repo.saveSession(session);
}

class DeleteJaapSession implements UseCase<void, String> {
  const DeleteJaapSession(this._repo);
  final JaapRepository _repo;
  @override
  ResultFuture<void> call(String id) => _repo.deleteSession(id);
}

class GetJaapStats implements UseCase<JaapStats, NoParams> {
  const GetJaapStats(this._repo);
  final JaapRepository _repo;
  @override
  ResultFuture<JaapStats> call(NoParams params) async =>
      (await _repo.getSessions()).map((s) => JaapStats.from(s, clock.now()));
}
