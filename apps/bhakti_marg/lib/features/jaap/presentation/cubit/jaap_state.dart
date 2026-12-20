part of 'jaap_cubit.dart';

class JaapState extends Equatable {
  const JaapState({
    this.status = LoadStatus.initial,
    this.mantras = const [],
    this.mantra,
    this.count = 0,
    this.target = AppConstants.defaultJaapTarget,
    this.startedAt,
    this.malaCelebration = 0,
    this.targetReached = false,
    this.todayBefore = 0,
    this.lastSaved,
  });

  final LoadStatus status;
  final List<JaapMantra> mantras;
  final JaapMantra? mantra;
  final int count;
  final int target;
  final DateTime? startedAt;
  /// Increments every time a mala (108) completes; UI listens to animate.
  final int malaCelebration;
  final bool targetReached;
  /// Today's count before this session (for the "today" ring).
  final int todayBefore;
  final JaapSession? lastSaved;

  int get beadInMala => count % AppConstants.malaBeads;
  int get malas => count ~/ AppConstants.malaBeads;
  double get progress => target == 0 ? 0 : (count / target).clamp(0.0, 1.0);
  int get todayTotal => todayBefore + count;

  JaapState copyWith({
    LoadStatus? status,
    List<JaapMantra>? mantras,
    JaapMantra? mantra,
    int? count,
    int? target,
    DateTime? startedAt,
    bool clearStart = false,
    int? malaCelebration,
    bool? targetReached,
    int? todayBefore,
    JaapSession? lastSaved,
  }) =>
      JaapState(
        status: status ?? this.status,
        mantras: mantras ?? this.mantras,
        mantra: mantra ?? this.mantra,
        count: count ?? this.count,
        target: target ?? this.target,
        startedAt: clearStart ? null : startedAt ?? this.startedAt,
        malaCelebration: malaCelebration ?? this.malaCelebration,
        targetReached: targetReached ?? this.targetReached,
        todayBefore: todayBefore ?? this.todayBefore,
        lastSaved: lastSaved ?? this.lastSaved,
      );

  @override
  List<Object?> get props => [status, mantras, mantra, count, target, startedAt, malaCelebration, targetReached, todayBefore, lastSaved];
}
