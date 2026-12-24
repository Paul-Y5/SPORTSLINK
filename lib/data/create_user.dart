import 'package:sports_link/models/jogador.dart';

/// Creates a new Jogador user
Jogador createUser({
  required int id,
  required String nome,
  required String email,
  String? numTele,
  String? nacionalidade,
  DateTime? dataNascimento,
  double? altura,
  double? peso,
  String? descricao,
}) {
  return Jogador(
    id: id,
    nome: nome,
    email: email,
    numTele: numTele,
    nacionalidade: nacionalidade,
    dataNascimento: dataNascimento,
    altura: altura,
    peso: peso,
    descricao: descricao,
    isInPartida: false,
    isOnline: false,
  );
}
