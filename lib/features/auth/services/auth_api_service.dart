import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../models/user_model.dart';

class AuthApiService {
  /// LOGIN
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await http.get(Uri.parse(ApiConstants.users));

    if (response.statusCode == 200) {
      final List users = jsonDecode(response.body);

      final user = users.firstWhere(
        (u) => u['email'] == email && u['password'] == password,
        orElse: () => null,
      );

      if (user == null) {
        throw Exception('Invalid email or password');
      }

      return UserModel.fromJson(user);
    } else {
      throw Exception('Login failed');
    }
  }

  /// REGISTER (🔥 MOCKAPI SAFE)
  Future<void> register({
    required String email,
    required String password,
  }) async {
    final body = {
      "email": email,
      "password": password,
      "name": email.split('@').first,
      "createdAt": DateTime.now().toIso8601String(),
    };

    final response = await http.post(
      Uri.parse(ApiConstants.users),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Registration failed (${response.statusCode})');
    }
  }
}
