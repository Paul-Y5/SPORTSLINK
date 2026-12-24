import 'package:sports_link/models/conquista.dart';

/// A player. Contacts, birth date and body measures only come for the signed-in user.
class Jogador {
  final int id;
  final String nome;
  final String email;
  final String? numTele;
  final String? nacionalidade;
  final DateTime? dataNascimento;
  final String? descricao;
  final double? peso; // kg
  final double? altura; // m
  final int nivel;
  int xp;
  final List<Conquista> conquistas;

  Jogador({
    required this.id,
    required this.nome,
    this.email = '',
    this.numTele,
    this.nacionalidade,
    this.dataNascimento,
    this.descricao,
    this.peso,
    this.altura,
    this.nivel = 1,
    this.xp = 0,
    this.conquistas = const [],
  });

  /// The profile has the account under "utilizador"; the friends list is flat.
  factory Jogador.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> conta = json['utilizador'] ?? json;
    return Jogador(
      id: json['id'] as int,
      nome: conta['nome'] as String? ?? '',
      email: conta['email'] as String? ?? '',
      numTele: conta['num_tele'] as String?,
      nacionalidade: conta['nacionalidade'] as String?,
      dataNascimento:
          json['data_nascimento'] == null ? null : DateTime.parse(json['data_nascimento']),
      descricao: json['descricao'] as String?,
      peso: (json['peso'] as num?)?.toDouble(),
      altura: (json['altura'] as num?)?.toDouble(),
      nivel: (json['level'] as num?)?.toInt() ?? 1,
      xp: json['xp'] as int? ?? 0,
      conquistas: [for (final c in json['conquistas'] ?? []) Conquista.fromJson(c)],
    );
  }

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  int? get idade {
    final nascimento = dataNascimento;
    if (nascimento == null) return null;
    final hoje = DateTime.now();
    final jaFezAnos = (hoje.month, hoje.day).compareTo((nascimento.month, nascimento.day)) >= 0;
    return hoje.year - nascimento.year - (jaFezAnos ? 0 : 1);
  }

  /// Same rule as the server: level n starts at 100 × (n − 1)² points.
  int get xpProximoNivel => 100 * nivel * nivel;

  /// Progress to the next level, from 0 to 1.
  double get progressToNextLevel {
    final base = 100 * (nivel - 1) * (nivel - 1);
    return ((xp - base) / (xpProximoNivel - base)).clamp(0.0, 1.0);
  }
}

extension on (int, int) {
  int compareTo((int, int) outro) => $1 != outro.$1 ? $1 - outro.$1 : $2 - outro.$2;
}
