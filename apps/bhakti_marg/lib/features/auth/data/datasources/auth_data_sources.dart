import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/app_user.dart';

abstract interface class AuthDataSource {
  Stream<AppUser?> watchUser();
  Future<AppUser> continueAsGuest();
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> signUp(String name, String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

/// Firebase Authentication: anonymous guests that can later be upgraded to
/// an email account without losing their jaap / puja history.
class FirebaseAuthDataSource implements AuthDataSource {
  FirebaseAuthDataSource(this._auth);
  final FirebaseAuth _auth;

  AppUser _map(User u) => AppUser(
        id: u.uid,
        displayName: u.displayName ?? '',
        email: u.email,
        isGuest: u.isAnonymous,
        cloudSynced: true,
      );

  @override
  Stream<AppUser?> watchUser() => _auth.userChanges().map((u) => u == null ? null : _map(u));

  @override
  Future<AppUser> continueAsGuest() => _run(() async {
        final current = _auth.currentUser;
        if (current != null) return _map(current);
        final cred = await _auth.signInAnonymously();
        return _map(cred.user!);
      });

  @override
  Future<AppUser> signIn(String email, String password) => _run(() async {
        final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
        return _map(cred.user!);
      });

  @override
  Future<AppUser> signUp(String name, String email, String password) => _run(() async {
        final current = _auth.currentUser;
        final credential = EmailAuthProvider.credential(email: email, password: password);
        // Upgrade the anonymous account in place so history is preserved.
        final user = current != null && current.isAnonymous
            ? (await current.linkWithCredential(credential)).user!
            : (await _auth.createUserWithEmailAndPassword(email: email, password: password)).user!;
        await user.updateDisplayName(name);
        await user.reload();
        return _map(_auth.currentUser ?? user);
      });

  @override
  Future<void> sendPasswordReset(String email) => _run(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _run(() async {
        await _auth.signOut();
        await _auth.signInAnonymously();
      });

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendly(e.code, e.message));
    }
  }

  static String _friendly(String code, String? fallback) => switch (code) {
        'invalid-email' => 'That email address looks incorrect.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
        'email-already-in-use' || 'credential-already-in-use' => 'An account already exists for that email.',
        'weak-password' => 'Please choose a stronger password (6+ characters).',
        'network-request-failed' => 'No internet connection.',
        'operation-not-allowed' => 'This sign-in method is not enabled in Firebase.',
        _ => fallback ?? 'Authentication failed.',
      };
}

/// Used when Firebase is not configured: a persistent on-device guest.
class LocalAuthDataSource implements AuthDataSource {
  LocalAuthDataSource(this._store);
  final KeyValueStore _store;
  final _controller = StreamController<AppUser?>.broadcast();
  static const _key = 'auth.localGuestId';

  AppUser? get _current {
    final id = _store.getString(_key);
    return id == null ? null : AppUser(id: id, isGuest: true);
  }

  @override
  Stream<AppUser?> watchUser() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> continueAsGuest() async {
    final existing = _current;
    if (existing != null) return existing;
    await _store.setString(_key, const Uuid().v4());
    final user = _current!;
    _controller.add(user);
    return user;
  }

  static const _unavailable = AuthException('Cloud accounts need Firebase to be configured. Your data is saved on this device.');

  @override
  Future<AppUser> signIn(String email, String password) => throw _unavailable;
  @override
  Future<AppUser> signUp(String name, String email, String password) => throw _unavailable;
  @override
  Future<void> sendPasswordReset(String email) => throw _unavailable;
  @override
  Future<void> signOut() async {}
}
