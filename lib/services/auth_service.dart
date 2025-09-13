import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl =
      "http://localhost:8000"; // TODO: cambia per prod
  final _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/token');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data; // <-- ✅ ritorna la mappa con access_token e refresh_token
      } else {
        return null;
      }
    } catch (e) {
      print("Errore login: $e");
      return null;
    }
  }

  Future<bool> logout() async {
    final accessToken = await _storage.read(key: "access_token");

    if (accessToken == null) {
      return false; // non loggato
    }

    final url = Uri.parse('$baseUrl/auth/logout');
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
    );

    if (response.statusCode == 200) {
      // Rimuovo i token dal secure storage
      await _storage.delete(key: "access_token");
      await _storage.delete(key: "refresh_token");
      return true;
    }
    return false;
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: "access_token");
  }
}
