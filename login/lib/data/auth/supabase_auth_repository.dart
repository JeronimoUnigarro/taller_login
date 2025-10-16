import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/errors/app_failure.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient client;
  const SupabaseAuthRepository(this.client);

  @override
  Future<UserEntity?> getCurrentUser() async {
    final u = client.auth.currentUser;
    if (u == null) return null;
    return UserEntity(id: u.id, email: u.email ?? '', fullName: u.userMetadata?['full_name']);
  }

  @override
  Future<UserEntity> signIn({required String email, required String password}) async {
    try {
      final res = await client.auth.signInWithPassword(email: email, password: password);
      final u = res.user;
      if (u == null) throw const AppFailure('Error de autenticación');
      return UserEntity(id: u.id, email: u.email ?? '', fullName: u.userMetadata?['full_name']);
    } catch (e) {
      throw AppFailure('No fue posible iniciar sesión. ${_msg(e)}');
    }
  }

  @override
  Future<UserEntity> signUp({required String email, required String password, String? fullName}) async {
    try {
      final res = await client.auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );
      final u = res.user;
      if (u == null) throw const AppFailure('Registro fallido');
      return UserEntity(id: u.id, email: u.email ?? '', fullName: fullName);
    } catch (e) {
      throw AppFailure('No fue posible registrar la cuenta. ${_msg(e)}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      throw AppFailure('No fue posible cerrar sesión. ${_msg(e)}');
    }
  }

  String _msg(Object e) => e.toString();
}