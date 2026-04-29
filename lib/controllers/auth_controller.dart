import '../services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController {
  final AuthService _authService = AuthService();
  final supabase = Supabase.instance.client;

  // ================= LOGIN =================
  Future<String?> login(String email, String password) async {
    try {
      final response = await _authService.signIn(email, password);

      final user = response.user;
      if (user == null) {
        throw Exception("User tidak ditemukan setelah login");
      }

      final data = await supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        throw Exception("Data user tidak ada di tabel users");
      }

      return data['role']?.toString().trim().toLowerCase();
    } catch (e) {
      print("LOGIN ERROR: $e");
      rethrow;
    }
  }

  // ================= REGISTER =================
  Future<void> register(String email, String password) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;

    // ❗ tetap insert walaupun user null
    final userId = user?.id ?? response.session?.user.id;

    if (userId != null) {
      await supabase.from('users').insert({
        'id': userId,
        'email': email,
        'role': 'siswa',
      });
    } else {
      throw Exception("User ID tidak ditemukan");
    }
  }
}
