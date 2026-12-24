import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/models/jogador.dart';

void main() {
  group('Jogador Gamification Tests', () {
    test('Should parse XP and Level from JSON', () {
      final json = {
        'id': 1,
        'nome': 'Test User',
        'email': 'test@example.com',
        'data_nascimento': '2000-01-01',
        'level': 2.0,
        'xp': 150
      };

      final jogador = Jogador.fromJson(json);

      expect(jogador.nivel, 2.0);
      expect(jogador.xp, 150);
    });

    test('Should calculate progress to next level', () {
      // Level 1: 1-99 XP
      // Level 2: 100-399 XP (Base 100, Next Base 400) -> Delta 300
      
      // Case 1: Just leveled up to Level 2 (100 XP)
      var jogador = Jogador(
        id: 1, 
        nome: '', 
        email: '',
        dataNascimento: DateTime(2000),
        nivel: 2.0,
        xp: 100
      );
      // Progress = (100 - 100) / 300 = 0.0
      expect(jogador.progressToNextLevel, 0.0);

      // Case 2: Halfway through Level 2 (250 XP)
      // Progress = (250 - 100) / 300 = 150 / 300 = 0.5
      jogador.xp = 250;
      expect(jogador.progressToNextLevel, 0.5);

      // Case 3: Almost Level 3 (399 XP)
      // Progress = (399 - 100) / 300 = 299 / 300 ~= 0.99
      jogador.xp = 399;
      expect(jogador.progressToNextLevel, closeTo(0.996, 0.01));
    });
  });
}
