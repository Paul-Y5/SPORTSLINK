import 'package:sports_link/models/conquista.dart';
import 'package:sports_link/services/api_service.dart';

class GamificationService {
  Future<List<Conquista>> getAchievements() async {
    final data = await ApiService().getConquistas();
    return data.map((json) => Conquista.fromJson(json)).toList();
  }
}
