import '../../../../core/utils/typedefs.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();
  ResultFuture<AppUser> continueAsGuest();
  ResultFuture<AppUser> signInWithEmail({required String email, required String password});
  ResultFuture<AppUser> signUpWithEmail({required String name, required String email, required String password});
  ResultFuture<void> sendPasswordReset(String email);
  ResultFuture<void> signOut();
}
