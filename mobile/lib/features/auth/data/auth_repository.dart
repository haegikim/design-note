import 'package:dio/dio.dart';

class AuthRepository {
  final Dio dio;

  AuthRepository(this.dio);

  Future<String> signIn({required String email, required String password}) async {
    final response = await dio.post(
      '/auth/signin',
      data: {
        'email': email,
        'password': password,
      },
    );
    return response.data['access_token'] as String;
  }

  Future<String> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await dio.post(
      '/auth/signup',
      data: {
        'email': email,
        'password': password,
        if (fullName != null && fullName.trim().isNotEmpty) 'full_name': fullName,
      },
    );
    return response.data['access_token'] as String;
  }
}
