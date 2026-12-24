import 'package:sports_link/models/avaliation.dart';
import 'package:sports_link/models/conquista.dart';
import 'package:sports_link/models/desportos.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/models/perfil_arrendador.dart';
import 'package:sports_link/models/utilizador.dart';

/// Player model extending Utilizador, compatible with backend API.
/// Can optionally also be an Arrendador via perfilArrendador.
class Jogador extends Utilizador {
  DateTime? dataNascimento;
  String? descricao;
  double? peso;
  double? altura;
  double nivel;
  int xp;

  List<Desportos> desportos = [];
  List<Utilizador> amigos = [];
  List<Utilizador> pedidosAmizade = [];
  List<Avaliation> avaliacoes = [];
  int numAvaliacoes = 0;
  double mediaAvaliacoes = 0.0;

  bool isInPartida = false;
  bool isOnline = false;

  List<Partida> partidas = [];
  List<Conquista> conquistas = [];
  
  /// Perfil de Arrendador (composição) - null se não for arrendador
  PerfilArrendador? perfilArrendador;

  /// Check if this Jogador is also an Arrendador
  bool get isArrendador => perfilArrendador != null;

  /// Calculate age from birth date
  int? get idade {
    if (dataNascimento == null) return null;
    final now = DateTime.now();
    int age = now.year - dataNascimento!.year;
    if (now.month < dataNascimento!.month ||
        (now.month == dataNascimento!.month && now.day < dataNascimento!.day)) {
      age--;
    }
    return age;
  }

  Jogador({
    required super.id,
    required super.nome,
    required super.email,
    super.numTele,
    super.nacionalidade,
    super.fotoUrl,
    super.isActive,
    super.createdAt,
    this.dataNascimento,
    this.descricao,
    this.peso,
    this.altura,
    this.nivel = 1.0,
    this.xp = 0,
    this.isInPartida = false,
    this.isOnline = false,
    this.perfilArrendador,
  });

  /// Calculate progress to next level (0.0 to 1.0)
  double get progressToNextLevel {
    int currentLevel = nivel.toInt();
    int currentLevelBaseXp = 100 * (currentLevel - 1) * (currentLevel - 1);
    int nextLevelXp = 100 * (currentLevel) * (currentLevel);
    int xpNeededForNext = nextLevelXp - currentLevelBaseXp;
    int xpInCurrentLevel = xp - currentLevelBaseXp;
    if (xpNeededForNext <= 0) return 1.0;
    return (xpInCurrentLevel / xpNeededForNext).clamp(0.0, 1.0);
  }

  /// Ativar perfil de arrendador
  void ativarArrendador({required String iban}) {
    perfilArrendador = PerfilArrendador(iban: iban);
  }

  /// Desativar perfil de arrendador
  void desativarArrendador() {
    perfilArrendador = null;
  }

  /// Create from backend JSON response
  factory Jogador.fromJson(Map<String, dynamic> json) {
    final userData = json['utilizador'] ?? json;
    
    final jogador = Jogador(
      id: userData['id'] as int? ?? json['id'] as int,
      nome: userData['nome'] as String? ?? '',
      email: userData['email'] as String? ?? '',
      numTele: userData['num_tele'] as String?,
      nacionalidade: userData['nacionalidade'] as String?,
      fotoUrl: userData['foto_url'] as String?,
      isActive: userData['is_active'] as bool? ?? true,
      createdAt: userData['created_at'] != null 
          ? DateTime.parse(userData['created_at']) 
          : null,
      dataNascimento: json['data_nascimento'] != null 
          ? DateTime.parse(json['data_nascimento']) 
          : null,
      descricao: json['descricao'] as String?,
      peso: (json['peso'] as num?)?.toDouble(),
      altura: (json['altura'] as num?)?.toDouble(),
      nivel: (json['level'] as num?)?.toDouble() ?? 1.0,
      xp: json['xp'] as int? ?? 0,
    );
    
    // Parse conquistas
    jogador.conquistas = (json['conquistas'] as List<dynamic>? ?? [])
        .map((e) => Conquista.fromJson(e))
        .toList();
    
    // Parse perfil arrendador if present
    if (json['perfil_arrendador'] != null) {
      jogador.perfilArrendador = PerfilArrendador.fromJson(json['perfil_arrendador']);
    }
    
    return jogador;
  }

  @override
  Map<String, dynamic> toJson() {
    final json = {
      ...super.toJson(),
      'data_nascimento': dataNascimento?.toIso8601String().split('T')[0],
      'descricao': descricao,
      'peso': peso,
      'altura': altura,
      'nivel': nivel,
    };
    
    if (perfilArrendador != null) {
      json['perfil_arrendador'] = perfilArrendador!.toJson();
    }
    
    return json;
  }

  @override
  String toString() {
    return 'Jogador{id: $id, nome: $nome, email: $email, isArrendador: $isArrendador}';
  }

  // Setters (fluent API)
  Jogador setAltura(double? altura) {
    this.altura = altura;
    return this;
  }

  Jogador setPeso(double? peso) {
    this.peso = peso;
    return this;
  }

  Jogador setDescricao(String descricao) {
    this.descricao = descricao;
    return this;
  }

  Jogador setPartidas(List<Partida> partidas) {
    this.partidas = partidas;
    return this;
  }

  Jogador setAmigos(List<Utilizador> amigos) {
    this.amigos = amigos;
    return this;
  }

  Jogador setDesportos(List<Desportos> desportos) {
    this.desportos = desportos;
    return this;
  }

  Jogador setAvaliacoes(List<Avaliation> avaliacoes) {
    this.avaliacoes = avaliacoes;
    return this;
  }
  
  Jogador setNumAvaliacoes(int num) {
    numAvaliacoes = num;
    return this;
  }

  // Friend management
  void adicionarAmigo(Utilizador amigo) => amigos.add(amigo);
  void removerAmigo(Utilizador amigo) => amigos.remove(amigo);
  void addFriendRequest(Utilizador amigo) => pedidosAmizade.add(amigo);
  void removeFriendRequest(Utilizador amigo) => pedidosAmizade.remove(amigo);

  // Match management
  void adicionarPartida(Partida partida) => partidas.add(partida);
  void removerPartida(Partida partida) => partidas.remove(partida);

  // Sport management
  void adicionarDesporto(Desportos desporto) {
    if (!desportos.contains(desporto)) {
      desportos.add(desporto);
    }
  }

  void removerDesporto(Desportos desporto) {
    desportos.remove(desporto);
  }

  // Achievement management
  void adicionarConquista(Conquista conquista) => conquistas.add(conquista);

  void desbloquearConquista(String nomeConquista) {
    for (var conquista in conquistas) {
      if (conquista.nome == nomeConquista) {
        conquista.desbloquear();
      }
    }
  }

  // Evaluation management
  void addAvaliation(Avaliation avaliacao) {
    avaliacoes.add(avaliacao);
    numAvaliacoes++;
    mediaAvaliacoes = (mediaAvaliacoes * (numAvaliacoes - 1) + avaliacao.rating) / numAvaliacoes;
  }

  void removeAvaliation(Avaliation avaliacao) {
    if (avaliacoes.remove(avaliacao)) {
      numAvaliacoes--;
      if (numAvaliacoes > 0) {
        mediaAvaliacoes = (mediaAvaliacoes * (numAvaliacoes + 1) - avaliacao.rating) / numAvaliacoes;
      } else {
        mediaAvaliacoes = 0.0;
      }
    }
  }
}
