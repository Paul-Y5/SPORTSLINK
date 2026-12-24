import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sports_link/models/conquista.dart';
import 'package:sports_link/services/auth_service.dart';

class GamificationService {
  static const String baseUrl = 'http://192.168.1.65:8000/api/gamification';
  final AuthService _authService = AuthService();

  Future<List<Conquista>> getAchievements() async {
    final token = await _authService.getAccessToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await http.get(
      Uri.parse('$baseUrl/achievements'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Conquista.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load achievements');
    }
  }
}
