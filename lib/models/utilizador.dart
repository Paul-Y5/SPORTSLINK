/// Base user model compatible with backend API.
class Utilizador {
  final int id;
  String nome;
  String email;
  String? numTele;
  String? nacionalidade;
  String? fotoUrl;
  bool isActive;
  DateTime? createdAt;
  
  List<String> notificacoes = [];

  Utilizador({
    required this.id,
    required this.nome,
    required this.email,
    this.numTele,
    this.nacionalidade,
    this.fotoUrl,
    this.isActive = true,
    this.createdAt,
  });

  /// Create from backend JSON response
  factory Utilizador.fromJson(Map<String, dynamic> json) {
    return Utilizador(
      id: json['id'] as int,
      nome: json['nome'] as String? ?? '',
      email: json['email'] as String? ?? '',
      numTele: json['num_tele'] as String?,
      nacionalidade: json['nacionalidade'] as String?,
      fotoUrl: json['foto_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'num_tele': numTele,
      'nacionalidade': nacionalidade,
      'foto_url': fotoUrl,
    };
  }

  @override
  String toString() {
    return 'Utilizador{id: $id, nome: $nome, email: $email}';
  }
}