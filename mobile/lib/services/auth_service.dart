import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import 'token_storage.dart';

class AuthResult {
  final bool success;
  final String? error;

  AuthResult({required this.success, this.error});
}

class AuthService {
  final DioClient _dioClient = DioClient();

  Future<AuthResult> login(String username, String password) async {
    try {
      final response = await _dioClient.post('auth/login', data: {
        'username': username,
        'password': password,
      });
      final token = response.data['token'] as String;
      await TokenStorage.saveToken(token);
      return AuthResult(success: true);
    } on DioException catch (e) {
      return AuthResult(
          success: false,
          error: e.response?.data?['message']?.toString() ?? 'Login failed');
    } catch (e) {
      return AuthResult(success: false, error: 'Something went wrong');
    }
  }

  Future<AuthResult> register(String username, String password) async {
    try {
      final response = await _dioClient.post('auth/register', data: {
        'username': username,
        'password': password,
      });
      final token = response.data['token'] as String;
      await TokenStorage.saveToken(token);
      return AuthResult(success: true);
    } on DioException catch (e) {
      return AuthResult(
          success: false,
          error: e.response?.data?['message']?.toString() ??
              'Registration failed');
    } catch (e) {
      return AuthResult(success: false, error: 'Something went wrong');
    }
  }

  Future<void> logout() async {
    await TokenStorage.clearToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await TokenStorage.getToken();
    return token != null && token.isNotEmpty;
  }
}
