import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:teinte/data/models/user_profile.dart';
import 'package:teinte/data/repositories/user_repository.dart';
import 'package:teinte/data/services/firebase_auth_service.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String? displayName;

  const AuthSignUpRequested({
    required this.email,
    required this.password,
    this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthDeleteAccountRequested extends AuthEvent {
  const AuthDeleteAccountRequested();
}

class AuthPreferencesUpdated extends AuthEvent {
  final UserPreferences preferences;

  const AuthPreferencesUpdated({required this.preferences});

  @override
  List<Object?> get props => [preferences];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final UserProfile profile;

  const Authenticated(this.profile);

  @override
  List<Object?> get props => [profile];
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthPasswordResetSent extends AuthState {
  const AuthPasswordResetSent();
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuthService _authService;
  final UserRepository _userRepository;

  AuthBloc({
    required FirebaseAuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository,
        super(const AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthPasswordResetRequested>(_onPasswordReset);
    on<AuthDeleteAccountRequested>(_onDeleteAccount);
    on<AuthPreferencesUpdated>(_onPreferencesUpdated);

    _authService.authStateChanges.listen((user) {
      if (user == null) {
        add(const AuthStarted());
      }
    });
  }

  Future<void> _onAuthStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final user = _authService.currentUser;
    if (user != null) {
      try {
        var profile = await _userRepository.getProfile(user.uid);
        if (profile == null) {
          // Auth user exists but DB profile missing — create it
          profile = UserProfile(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName,
            createdAt: DateTime.now(),
          );
          await _userRepository.saveProfile(profile);
        }
        emit(Authenticated(profile));
      } catch (_) {
        emit(const Unauthenticated());
      }
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onSignUp(AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _authService.signUp(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
      final profile = UserProfile(
        uid: user.uid,
        email: user.email ?? event.email,
        displayName: user.displayName ?? event.displayName,
        createdAt: DateTime.now(),
      );
      await _userRepository.saveProfile(profile);
      emit(Authenticated(profile));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignIn(AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _authService.signIn(
        email: event.email,
        password: event.password,
      );
      var profile = await _userRepository.getProfile(user.uid);
      if (profile == null) {
        profile = UserProfile(
          uid: user.uid,
          email: user.email ?? event.email,
          displayName: user.displayName,
          createdAt: DateTime.now(),
        );
        await _userRepository.saveProfile(profile);
      }
      emit(Authenticated(profile));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignOut(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await _authService.signOut();
    emit(const Unauthenticated());
  }

  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authService.sendPasswordResetEmail(event.email);
      emit(const AuthPasswordResetSent());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final uid = _authService.currentUser?.uid;
      if (uid != null) {
        await _userRepository.deleteProfile(uid);
      }
      await _authService.deleteAccount();
      emit(const Unauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onPreferencesUpdated(
    AuthPreferencesUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! Authenticated) return;
    try {
      final updated = current.profile.copyWith(
        preferences: event.preferences,
      );
      await _userRepository.updateProfile(updated);
      emit(Authenticated(updated));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
