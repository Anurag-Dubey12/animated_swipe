import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_sources.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._source);
  final AuthDataSource _source;

  @override
  Stream<AppUser?> watchUser() => _source.watchUser();

  @override
  ResultFuture<AppUser> continueAsGuest() => guard(_source.continueAsGuest);

  @override
  ResultFuture<AppUser> signInWithEmail({required String email, required String password}) =>
      guard(() => _source.signIn(email.trim(), password));

  @override
  ResultFuture<AppUser> signUpWithEmail({required String name, required String email, required String password}) =>
      guard(() => _source.signUp(name.trim(), email.trim(), password));

  @override
  ResultFuture<void> sendPasswordReset(String email) => guard(() => _source.sendPasswordReset(email.trim()));

  @override
  ResultFuture<void> signOut() => guard(_source.signOut);
}
