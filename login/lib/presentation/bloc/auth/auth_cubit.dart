import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../data/auth/supabase_auth_repository.dart';
import '../../../domain/entities/user.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SupabaseAuthRepository _repo;

  AuthCubit(SupabaseClient client)
      : _repo = SupabaseAuthRepository(client),
        super(const AuthState.initial());

  Future<void> checkSession() async {
    final user = await _repo.getCurrentUser();
    emit(state.copyWith(status: AuthStatus.authenticated, user: user));
  }

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _repo.signIn(email: email, password: password);
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: AuthStatus.error, error: msg));
    }
  }

  Future<void> signUp(String email, String password, {String? fullName}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _repo.signUp(email: email, password: password, fullName: fullName);
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: AuthStatus.error, error: msg));
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      await _repo.signOut();
      emit(const AuthState.initial());
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: AuthStatus.error, error: msg));
    }
  }
}