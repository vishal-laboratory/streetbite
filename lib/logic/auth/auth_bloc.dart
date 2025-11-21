import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:streetbite/data/repositories/auth_repository.dart';
import 'package:streetbite/logic/auth/auth_event.dart';
import 'package:streetbite/logic/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription? _authStatusSubscription;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.unknown()) {
    on<AuthStatusChanged>(_onAuthStatusChanged);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthSignUpRequested>(_onAuthSignUpRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);

    _authStatusSubscription = _authRepository.authStateChanges.listen(
      (state) => add(AuthStatusChanged(state.session?.user)),
    );
  }

  Future<void> _onAuthStatusChanged(
    AuthStatusChanged event,
    Emitter<AuthState> emit,
  ) async {
    if (event.user != null) {
      try {
        final userModel = await _authRepository.getCurrentUserDetails();
        emit(AuthState.authenticated(userModel!));
      } catch (e) {
        // Fallback if user details fetch fails but auth is valid
        emit(const AuthState.unauthenticated(error: "Failed to fetch user details"));
      }
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      await _authRepository.signIn(email: event.email, password: event.password);
      // Status change listener will handle the success state
    } catch (e) {
      emit(AuthState.unauthenticated(error: e.toString()));
    }
  }

  Future<void> _onAuthSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      await _authRepository.signUp(email: event.email, password: event.password);
      // Check if user is created but session is null (email verification required)
      final currentUser = _authRepository.currentUser;
      if (currentUser != null) {
         // If session is established, the listener will catch it.
         // If no session (email confirmation needed), we need to tell UI.
         // However, we can't easily know if session is pending or just delayed without checking session
         // But for typical Supabase flow, if email confirm is on, session is null.
         // We will emit a state that stops loading.
         // Wait a bit to see if listener catches session? No, that's racey.
         // We'll assume if no error thrown, it's success.
         // If session is null, it means "Check email".
         // Ideally we'd have a specific state for "VerificationRequired" but for now we can just
         // stop loading and maybe show a message if still unauthenticated.
         // But strictly, the listener handles state. If listener doesn't fire (no session), we are stuck in loading.
         // So we should emit unauthenticated (or a special info state) if successful but no auto-login.

         // Let's emit unauthenticated with a message if we are not authenticated yet
         if (state.status != AuthStatus.authenticated) {
            emit(const AuthState.unauthenticated(error: "Sign up successful! Please check your email to verify."));
         }
      }
    } catch (e) {
      emit(AuthState.unauthenticated(error: e.toString()));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _authStatusSubscription?.cancel();
    return super.close();
  }
}
