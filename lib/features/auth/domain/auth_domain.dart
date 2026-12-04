import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';

// ---------- Entity ----------
class AppUser extends Equatable {
  const AppUser({required this.uid, required this.email, this.displayName, this.isAdmin = false});

  final String uid;
  final String email;
  final String? displayName;

  /// Store owner / staff: can open the dashboard (`admins/{uid}` or claim).
  final bool isAdmin;

  String get firstName {
    final name = displayName?.trim();
    if (name == null || name.isEmpty) return email.split('@').first;
    return name.split(' ').first;
  }

  @override
  List<Object?> get props => [uid, email, displayName, isAdmin];
}

// ---------- Repository contract ----------
abstract interface class AuthRepository {
  Stream<AppUser?> get userChanges;
  AppUser? get currentUser;
  Future<Result<AppUser>> signIn({required String email, required String password});
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<Result<void>> sendPasswordReset(String email);
  Future<void> signOut();
}

// ---------- Use cases ----------
class WatchAuthState {
  const WatchAuthState(this._repo);
  final AuthRepository _repo;
  Stream<AppUser?> call() => _repo.userChanges;
}

class SignIn {
  const SignIn(this._repo);
  final AuthRepository _repo;
  Future<Result<AppUser>> call(String email, String password) =>
      _repo.signIn(email: email.trim(), password: password);
}

class SignUp {
  const SignUp(this._repo);
  final AuthRepository _repo;
  Future<Result<AppUser>> call(String name, String email, String password) =>
      _repo.signUp(name: name.trim(), email: email.trim(), password: password);
}

class SendPasswordReset {
  const SendPasswordReset(this._repo);
  final AuthRepository _repo;
  Future<Result<void>> call(String email) => _repo.sendPasswordReset(email.trim());
}

class SignOut {
  const SignOut(this._repo);
  final AuthRepository _repo;
  Future<void> call() => _repo.signOut();
}
