import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/remote_content_client.dart';
import '../../../../core/data/user_scope.dart';
import '../models/jaap_models.dart';

abstract interface class JaapRemoteDataSource {
  Future<List<JaapMantraModel>> fetchMantras();
  Future<List<JaapSessionModel>?> fetchSessions();
  Future<void> upsertSession(JaapSessionModel session);
  Future<void> deleteSession(String id);
}

class JaapRemoteDataSourceImpl implements JaapRemoteDataSource {
  JaapRemoteDataSourceImpl(this._content, this._scope);
  final RemoteContentClient _content;
  final UserScope _scope;

  @override
  Future<List<JaapMantraModel>> fetchMantras() async =>
      (await _content.fetchCollection(Collections.jaapMantras)).map(JaapMantraModel.fromJson).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  @override
  Future<List<JaapSessionModel>?> fetchSessions() async {
    final col = _scope.collection(Collections.jaapSessions);
    if (col == null) return null;
    final snap = await col.orderBy('startedAt', descending: true).limit(500).get().timeout(const Duration(seconds: 8));
    return snap.docs.map((d) => JaapSessionModel.fromJson({...d.data(), 'id': d.id})).toList();
  }

  @override
  Future<void> upsertSession(JaapSessionModel session) async =>
      _scope.collection(Collections.jaapSessions)?.doc(session.id).set(session.toJson());

  @override
  Future<void> deleteSession(String id) async => _scope.collection(Collections.jaapSessions)?.doc(id).delete();
}
