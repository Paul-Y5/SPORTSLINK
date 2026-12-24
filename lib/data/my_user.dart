import 'package:sports_link/data/mock_data.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/models/utilizador.dart';

/// Gets a user by ID from mock data
Utilizador getMyUser(int id) {
  if (mockUsers.isEmpty) {
    throw Exception('No users found in mock data.');
  }

  final user = mockUsers[id];
  if (user == null) {
    throw Exception('User with ID $id is not defined.');
  }
  
  return user;
}

/// Gets a user as Jogador by ID (throws if not a Jogador)
Jogador getJogador(int id) {
  final user = getMyUser(id);
  if (user is Jogador) {
    return user;
  }
  throw Exception('User with ID $id is not a Jogador.');
}

/// Checks if a user is also an arrendador
bool isArrendador(Utilizador user) {
  return user is Jogador && user.perfilArrendador != null;
}