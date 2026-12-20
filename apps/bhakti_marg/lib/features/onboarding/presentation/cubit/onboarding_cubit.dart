import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingState extends Equatable {
  const OnboardingState({this.page = 0, this.name = '', this.ishtaId, this.reminders = true});
  final int page;
  final String name;
  final String? ishtaId;
  final bool reminders;

  static const pageCount = 6;
  static const ishtaPage = 3;
  bool get isLast => page == pageCount - 1;
  bool get canContinue => page != ishtaPage || ishtaId != null;

  OnboardingState copyWith({int? page, String? name, String? ishtaId, bool? reminders}) =>
      OnboardingState(page: page ?? this.page, name: name ?? this.name, ishtaId: ishtaId ?? this.ishtaId, reminders: reminders ?? this.reminders);

  @override
  List<Object?> get props => [page, name, ishtaId, reminders];
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(const OnboardingState());

  void goTo(int page) => emit(state.copyWith(page: page.clamp(0, OnboardingState.pageCount - 1)));
  void next() => goTo(state.page + 1);
  void back() => goTo(state.page - 1);
  void setName(String v) => emit(state.copyWith(name: v));
  void chooseIshta(String id) => emit(state.copyWith(ishtaId: id));
  void setReminders(bool v) => emit(state.copyWith(reminders: v));
}
