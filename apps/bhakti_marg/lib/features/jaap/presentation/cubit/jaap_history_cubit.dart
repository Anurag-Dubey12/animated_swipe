import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/jaap_session.dart';
import '../../domain/entities/jaap_stats.dart';
import '../../domain/usecases/jaap_usecases.dart';

class JaapHistoryState extends Equatable {
  const JaapHistoryState({this.status = LoadStatus.initial, this.sessions = const [], this.stats = const JaapStats()});
  final LoadStatus status;
  final List<JaapSession> sessions;
  final JaapStats stats;
  @override
  List<Object?> get props => [status, sessions, stats];
}

class JaapHistoryCubit extends Cubit<JaapHistoryState> {
  JaapHistoryCubit({required GetJaapHistory getHistory, required DeleteJaapSession deleteSession, required SaveJaapSession saveSession})
      : _getHistory = getHistory,
        _delete = deleteSession,
        _save = saveSession,
        super(const JaapHistoryState());

  final GetJaapHistory _getHistory;
  final DeleteJaapSession _delete;
  final SaveJaapSession _save;

  Future<void> load() async {
    emit(JaapHistoryState(status: LoadStatus.loading, sessions: state.sessions, stats: state.stats));
    final r = await _getHistory(const NoParams());
    r.match(
      (_) => emit(const JaapHistoryState(status: LoadStatus.failure)),
      (list) => emit(JaapHistoryState(status: LoadStatus.success, sessions: list, stats: JaapStats.from(list, clock.now()))),
    );
  }

  Future<JaapSession?> delete(String id) async {
    final removed = state.sessions.where((s) => s.id == id).firstOrNull;
    final remaining = state.sessions.where((s) => s.id != id).toList();
    emit(JaapHistoryState(status: LoadStatus.success, sessions: remaining, stats: JaapStats.from(remaining, clock.now())));
    await _delete(id);
    return removed;
  }

  Future<void> restore(JaapSession s) async {
    await _save(s);
    await load();
  }
}
