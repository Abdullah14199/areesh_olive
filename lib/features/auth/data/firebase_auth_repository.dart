import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failures.dart';
import '../domain/auth_domain.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static AppUser? _map(User? u) => u == null
      ? null
      : AppUser(uid: u.uid, email: u.email ?? '', displayName: u.displayName);

  static Failure _mapError(Object e) {
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email' =>
          const Failure('wrong-credentials'),
        'email-already-in-use' => const Failure('email-in-use'),
        'weak-password' => const Failure('weak-password'),
        'too-many-requests' => const Failure('too-many-requests'),
        'network-request-failed' => Failure.network,
        _ => Failure('unknown', e.code),
      };
    }
    return Failure('unknown', e.toString());
  }

  @override
  Stream<AppUser?> get userChanges => _auth.userChanges().map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) =>
      guard(() async {
        final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
        return _map(cred.user)!;
      }, map: _mapError);

  @override
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      guard(() async {
        final cred =
            await _auth.createUserWithEmailAndPassword(email: email, password: password);
        final user = cred.user!;
        await user.updateDisplayName(name);
        await _db.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await user.reload();
        return AppUser(uid: user.uid, email: email, displayName: name);
      }, map: _mapError);

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      guard(() => _auth.sendPasswordResetEmail(email: email), map: _mapError);

  @override
  Future<void> signOut() => _auth.signOut();
}

/// Used until `flutterfire configure` has been run, so the store still
/// opens for browsing; every auth action reports a clear error instead.
class UnconfiguredAuthRepository implements AuthRepository {
  static const _failure = Failure('firebase-not-configured');

  @override
  Stream<AppUser?> get userChanges => Stream.value(null);
  @override
  AppUser? get currentUser => null;
  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) async =>
      const Err(_failure);
  @override
  Future<Result<AppUser>> signUp(
          {required String name, required String email, required String password}) async =>
      const Err(_failure);
  @override
  Future<Result<void>> sendPasswordReset(String email) async => const Err(_failure);
  @override
  Future<void> signOut() async {}
}
