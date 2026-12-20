import 'dart:async';

import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/entitlements.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/sankalp.dart';
import '../../domain/usecases/sankalp_usecases.dart';

enum SankalpStartResult { started, needsPremium, invalid }

class SankalpState extends Equatable {
  const SankalpState({this.status = LoadStatus.initial, this.items = const [], this.error});
  final LoadStatus status;
  final List<Sankalp> items;
  final String? error;

  DateTime get _today => clock.now();
  List<Sankalp> get active => items.where((s) => s.isActive(_today)).toList()..sort((a, b) => a.endDate.compareTo(b.endDate));
  List<Sankalp> get completed => items.where((s) => s.isComplete).toList();
  List<Sankalp> get lapsed => items.where((s) => s.isExpired(_today)).toList();

  SankalpState copyWith({LoadStatus? status, List<Sankalp>? items, String? error}) =>
      SankalpState(status: status ?? this.status, items: items ?? this.items, error: error);

  @override
  List<Object?> get props => [status, items, error];
}

class SankalpCubit extends Cubit<SankalpState> {
  SankalpCubit({
    required GetSankalps getSankalps,
    required WatchSankalps watchSankalps,
    required SaveSankalp saveSankalp,
    required DeleteSankalp deleteSankalp,
    required Entitlements entitlements,
  })  : _get = getSankalps,
        _save = saveSankalp,
        _delete = deleteSankalp,
        _entitlements = entitlements,
        super(const SankalpState()) {
    _sub = watchSankalps(const NoParams()).listen((items) => emit(state.copyWith(status: LoadStatus.success, items: items)));
  }

  final GetSankalps _get;
  final SaveSankalp _save;
  final DeleteSankalp _delete;
  final Entitlements _entitlements;
  late final StreamSubscription<List<Sankalp>> _sub;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _get(const NoParams());
    r.match(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (items) => emit(state.copyWith(status: LoadStatus.success, items: items)),
    );
  }

  Future<SankalpStartResult> start({
    required String title,
    required SankalpKind kind,
    required int target,
    required int days,
    String refId = '',
    int dailyGoal = 0,
  }) async {
    if (title.trim().isEmpty || target <= 0 || days <= 0 || days > 1100) return SankalpStartResult.invalid;
    if (!_entitlements.isPremium && state.active.length >= Entitlements.freeActiveSankalps) {
      return SankalpStartResult.needsPremium;
    }
    final s = Sankalp(
      id: const Uuid().v4(),
      title: title.trim(),
      kind: kind,
      target: target,
      startDate: Sankalp.dateOnly(clock.now()),
      durationDays: days,
      refId: refId,
      dailyGoal: dailyGoal,
    );
    final r = await _save(s);
    return r.isRight() ? SankalpStartResult.started : SankalpStartResult.invalid;
  }

  Future<SankalpStartResult> startTemplate(SankalpTemplate t) => start(
        title: t.title,
        kind: t.kind,
        target: t.target,
        days: t.days,
        refId: t.refId,
        dailyGoal: t.dailyGoal,
      );

  /// Manual +1 / -1 for paath, vrat and custom vows.
  Future<bool> mark(String id, int delta) async {
    final s = state.items.where((x) => x.id == id).firstOrNull;
    if (s == null) return false;
    final next = s.addProgress(clock.now(), delta);
    await _save(next);
    return !s.isComplete && next.isComplete;
  }

  Future<void> remove(String id) => _delete(id);

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
