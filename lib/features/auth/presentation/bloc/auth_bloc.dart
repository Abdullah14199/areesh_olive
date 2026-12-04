import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/auth_domain.dart';

// ---------- Events ----------
sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

final class _AuthUserChanged extends AuthEvent {
  const _AuthUserChanged(this.user);
  final AppUser? user;
  @override
  List<Object?> get props => [user];
}

final class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested(this.email, this.password);
  final String email;
  final String password;
  @override
  List<Object?> get props => [email];
}

final class AuthSignUpRequested extends AuthEvent {
  const AuthSignUpRequested(this.name, this.email, this.password);
  final String name;
  final String email;
  final String password;
  @override
  List<Object?> get props => [name, email];
}

final class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

// ---------- State ----------
enum AuthStatus { unknown, authenticated, unauthenticated }

enum AuthFormStatus { idle, submitting, success, resetSent, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.formStatus = AuthFormStatus.idle,
    this.failure,
  });

  final AuthStatus status;
  final AppUser? user;
  final AuthFormStatus formStatus;
  final Failure? failure;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isSubmitting => formStatus == AuthFormStatus.submitting;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? Function()? user,
    AuthFormStatus? formStatus,
    Failure? failure,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user != null ? user() : this.user,
        formStatus: formStatus ?? this.formStatus,
        failure: failure,
      );

  @override
  List<Object?> get props => [status, user, formStatus, failure];
}

// ---------- Bloc ----------
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required WatchAuthState watchAuthState,
    required SignIn signIn,
    required SignUp signUp,
    required SendPasswordReset sendPasswordReset,
    required SignOut signOut,
  })  : _watch = watchAuthState,
        _signIn = signIn,
        _signUp = signUp,
        _reset = sendPasswordReset,
        _signOut = signOut,
        super(const AuthState()) {
    on<AuthSubscriptionRequested>(_onSubscribe);
    on<_AuthUserChanged>(_onUserChanged);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthPasswordResetRequested>(_onReset);
    on<AuthSignOutRequested>((_, __) => _signOut());
  }

  final WatchAuthState _watch;
  final SignIn _signIn;
  final SignUp _signUp;
  final SendPasswordReset _reset;
  final SignOut _signOut;
  StreamSubscription<AppUser?>? _sub;

  void _onSubscribe(AuthSubscriptionRequested e, Emitter<AuthState> emit) {
    _sub?.cancel();
    _sub = _watch().listen((u) => add(_AuthUserChanged(u)));
  }

  void _onUserChanged(_AuthUserChanged e, Emitter<AuthState> emit) {
    emit(state.copyWith(
      status: e.user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated,
      user: () => e.user,
      formStatus: state.formStatus,
      failure: state.failure,
    ));
  }

  Future<void> _onSignIn(AuthSignInRequested e, Emitter<AuthState> emit) async {
    emit(state.copyWith(formStatus: AuthFormStatus.submitting));
    final r = await _signIn(e.email, e.password);
    _emitResult(r, emit);
  }

  Future<void> _onSignUp(AuthSignUpRequested e, Emitter<AuthState> emit) async {
    emit(state.copyWith(formStatus: AuthFormStatus.submitting));
    final r = await _signUp(e.name, e.email, e.password);
    _emitResult(r, emit);
  }

  void _emitResult(Result<AppUser> r, Emitter<AuthState> emit) {
    r.when(
      ok: (user) => emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: () => user,
        formStatus: AuthFormStatus.success,
      )),
      err: (f) => emit(state.copyWith(formStatus: AuthFormStatus.failure, failure: f)),
    );
  }

  Future<void> _onReset(AuthPasswordResetRequested e, Emitter<AuthState> emit) async {
    emit(state.copyWith(formStatus: AuthFormStatus.submitting));
    final r = await _reset(e.email);
    r.when(
      ok: (_) => emit(state.copyWith(formStatus: AuthFormStatus.resetSent)),
      err: (f) => emit(state.copyWith(formStatus: AuthFormStatus.failure, failure: f)),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
