part of 'auth_cubit.dart';

enum AuthStatus { unknown, signedIn }

class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user, this.busy = false, this.error, this.info});
  final AuthStatus status;
  final AppUser? user;
  final bool busy;
  final String? error;
  final String? info;

  AuthState copyWith({AuthStatus? status, AppUser? user, bool? busy, String? error, String? info}) =>
      AuthState(status: status ?? this.status, user: user ?? this.user, busy: busy ?? this.busy, error: error, info: info);

  @override
  List<Object?> get props => [status, user, busy, error, info];
}
