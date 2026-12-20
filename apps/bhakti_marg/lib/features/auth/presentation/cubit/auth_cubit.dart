import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required WatchUser watchUser,
    required ContinueAsGuest continueAsGuest,
    required SignInWithEmail signIn,
    required SignUpWithEmail signUp,
    required SendPasswordReset sendPasswordReset,
    required SignOut signOut,
  })  : _watch = watchUser,
        _guest = continueAsGuest,
        _signIn = signIn,
        _signUp = signUp,
        _reset = sendPasswordReset,
        _signOut = signOut,
        super(const AuthState());

  final WatchUser _watch;
  final ContinueAsGuest _guest;
  final SignInWithEmail _signIn;
  final SignUpWithEmail _signUp;
  final SendPasswordReset _reset;
  final SignOut _signOut;
  StreamSubscription<AppUser?>? _sub;

  /// Every visitor gets an account immediately (anonymous / on-device guest)
  /// so their jaap and puja history is never lost.
  Future<void> start() async {
    _sub ??= _watch(const NoParams()).listen((user) {
      if (user != null) emit(state.copyWith(status: AuthStatus.signedIn, user: user));
    });
    final result = await _guest(const NoParams());
    result.match(
      (f) => emit(state.copyWith(error: f.message)),
      (u) => emit(state.copyWith(status: AuthStatus.signedIn, user: u)),
    );
  }

  Future<bool> signIn(String email, String password) => _run(() => _signIn(Credentials(email: email, password: password)));

  Future<bool> signUp(String name, String email, String password) =>
      _run(() => _signUp(Credentials(email: email, password: password, name: name)));

  Future<bool> _run(Future<Either<Failure, AppUser>> Function() action) async {
    emit(state.copyWith(busy: true));
    final result = await action();
    return result.match(
      (f) {
        emit(state.copyWith(busy: false, error: f.message));
        return false;
      },
      (u) {
        emit(state.copyWith(busy: false, status: AuthStatus.signedIn, user: u));
        return true;
      },
    );
  }

  Future<void> resetPassword(String email) async {
    emit(state.copyWith(busy: true));
    final r = await _reset(email);
    r.match(
      (f) => emit(state.copyWith(busy: false, error: f.message)),
      (_) => emit(state.copyWith(busy: false, info: 'Password reset email sent.')),
    );
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    await start();
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
