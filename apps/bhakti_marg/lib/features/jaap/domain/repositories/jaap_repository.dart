import '../../../../core/utils/typedefs.dart';
import '../entities/jaap_mantra.dart';
import '../entities/jaap_session.dart';

abstract interface class JaapRepository {
  ResultFuture<List<JaapMantra>> getMantras();
  ResultFuture<List<JaapSession>> getSessions();
  ResultVoid saveSession(JaapSession session);
  ResultVoid deleteSession(String id);
}
