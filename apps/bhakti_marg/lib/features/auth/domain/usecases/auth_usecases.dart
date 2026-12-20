import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class WatchUser implements StreamUseCase<AppUser?, NoParams> {
  const WatchUser(this._repo);
  final AuthRepository _repo;
  @override
  Stream<AppUser?> call(NoParams params) => _repo.watchUser();
}

class ContinueAsGuest implements UseCase<AppUser, NoParams> {
  const ContinueAsGuest(this._repo);
  final AuthRepository _repo;
  @override
  ResultFuture<AppUser> call(NoParams params) => _repo.continueAsGuest();
}

class Credentials extends Equatable {
  const Credentials({required this.email, required this.password, this.name = ''});
  final String email;
  final String password;
  final String name;
  @override
  List<Object?> get props => [email, name];
}

class SignInWithEmail implements UseCase<AppUser, Credentials> {
  const SignInWithEmail(this._repo);
  final AuthRepository _repo;
  @override
  ResultFuture<AppUser> call(Credentials c) => _repo.signInWithEmail(email: c.email, password: c.password);
}

class SignUpWithEmail implements UseCase<AppUser, Credentials> {
  const SignUpWithEmail(this._repo);
  final AuthRepository _repo;
  @override
  ResultFuture<AppUser> call(Credentials c) => _repo.signUpWithEmail(name: c.name, email: c.email, password: c.password);
}

class SendPasswordReset implements UseCase<void, String> {
  const SendPasswordReset(this._repo);
  final AuthRepository _repo;
  @override
  ResultFuture<void> call(String email) => _repo.sendPasswordReset(email);
}

class SignOut implements UseCase<void, NoParams> {
  const SignOut(this._repo);
  final AuthRepository _repo;
  @override
  ResultFuture<void> call(NoParams params) => _repo.signOut();
}
