import 'package:dio/dio.dart';
import '../domain/token.dart';

class AuthRepository {
  final Dio dio;

  AuthRepository(this.dio);

  Future<Token> signIn({required String email, required String password}) async {
    final response = await dio.post(
      '/api/v1/auth/signin',
      data: {
        'email': email,
        'password': password,
      },
    );
    return Token.fromJson(response.data);
  }

  Future<Token> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await dio.post(
      '/api/v1/auth/signup',
      data: {
        'email': email,
        'password': password,
        if (fullName != null && fullName.trim().isNotEmpty) 'full_name': fullName,
      },
    );
    return Token.fromJson(response.data);
  }
}
