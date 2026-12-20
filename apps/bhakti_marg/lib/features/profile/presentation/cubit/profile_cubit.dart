import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../jaap/domain/entities/jaap_stats.dart';
import '../../../jaap/domain/usecases/jaap_usecases.dart';
import '../../../puja/domain/entities/puja_record.dart';
import '../../../puja/domain/usecases/puja_usecases.dart';

class Achievement extends Equatable {
  const Achievement(this.title, this.subtitle, this.icon, this.unlocked);
  final String title;
  final String subtitle;
  final String icon;
  final bool unlocked;
  @override
  List<Object?> get props => [title, unlocked];
}

class ProfileState extends Equatable {
  const ProfileState({this.jaap = const JaapStats(), this.puja = const PujaStats(), this.loaded = false});
  final JaapStats jaap;
  final PujaStats puja;
  final bool loaded;

  List<Achievement> get achievements => [
        Achievement('Pratham Mala', 'Complete your first mala', '📿', jaap.totalMalas >= 1),
        Achievement('Sadhak', 'Chant 10,000 names', '🕉️', jaap.totalCount >= 10000),
        Achievement('Lakh Jaap', 'Chant 1,00,000 names', '🌟', jaap.totalCount >= 100000),
        Achievement('Saptah', '7-day jaap streak', '🔥', jaap.longestStreak >= 7),
        Achievement('Mandal', '40-day jaap streak', '🏵️', jaap.longestStreak >= 40),
        Achievement('Pujari', 'Perform 11 pujas', '🪔', puja.total >= 11),
        Achievement('Nitya Puja', '21-day puja streak', '🌺', puja.longestStreak >= 21),
        Achievement('Bhakt', 'Perform 108 pujas', '🙏', puja.total >= 108),
      ];

  @override
  List<Object?> get props => [jaap, puja, loaded];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required GetJaapStats getJaapStats, required GetPujaStats getPujaStats})
      : _jaap = getJaapStats,
        _puja = getPujaStats,
        super(const ProfileState());

  final GetJaapStats _jaap;
  final GetPujaStats _puja;

  Future<void> load() async {
    final (j, p) = await (_jaap(const NoParams()), _puja(const NoParams())).wait;
    emit(ProfileState(jaap: j.getOrElse((_) => const JaapStats()), puja: p.getOrElse((_) => const PujaStats()), loaded: true));
  }
}
