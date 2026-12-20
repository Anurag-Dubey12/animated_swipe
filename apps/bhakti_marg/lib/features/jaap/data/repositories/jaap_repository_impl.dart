import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/data/offline_first.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/jaap_mantra.dart';
import '../../domain/entities/jaap_session.dart';
import '../../domain/repositories/jaap_repository.dart';
import '../datasources/jaap_local_data_source.dart';
import '../datasources/jaap_remote_data_source.dart';
import '../models/jaap_models.dart';

/// Local-first: every write lands on the device immediately and is mirrored
/// to Firestore in the background when the user has a cloud account.
class JaapRepositoryImpl implements JaapRepository {
  JaapRepositoryImpl({required this.local, required this.remote, required this.offlineFirst});
  final JaapLocalDataSource local;
  final JaapRemoteDataSource remote;
  final OfflineFirst offlineFirst;
  bool _synced = false;

  @override
  ResultFuture<List<JaapMantra>> getMantras() => guard(() => offlineFirst.load<JaapMantra>(
        remote: remote.fetchMantras,
        cached: () async => const [],
        saveCache: (_) async {},
        seed: local.getMantras,
      ));

  @override
  ResultFuture<List<JaapSession>> getSessions() => guard(() async {
        if (!_synced) await _pullOnce();
        return local.getSessions();
      });

  Future<void> _pullOnce() async {
    _synced = true;
    try {
      final cloud = await remote.fetchSessions();
      if (cloud == null) return;
      final byId = {for (final s in local.getSessions()) s.id: s};
      var changed = false;
      for (final s in cloud) {
        if (!byId.containsKey(s.id)) {
          byId[s.id] = s;
          changed = true;
        }
      }
      if (changed) await local.putSessions(byId.values.toList());
    } catch (e) {
      debugPrint('Jaap cloud sync skipped: $e');
    }
  }

  @override
  ResultVoid saveSession(JaapSession session) => guard(() async {
        final model = JaapSessionModel.fromEntity(session);
        final list = local.getSessions()..removeWhere((s) => s.id == session.id);
        await local.putSessions([...list, model]);
        remote.upsertSession(model).catchError((Object e) => debugPrint('Jaap upload failed: $e'));
        return unit;
      });

  @override
  ResultVoid deleteSession(String id) => guard(() async {
        await local.putSessions(local.getSessions()..removeWhere((s) => s.id == id));
        remote.deleteSession(id).catchError((Object e) => debugPrint('Jaap delete failed: $e'));
        return unit;
      });
}
