class Conquista {
  final String nome;
  final String descricao;
  bool desbloqueada;

  Conquista({
    required this.nome,
    required this.descricao,
    this.desbloqueada = false,
  });

  void desbloquear() {
    desbloqueada = true;
  }

  factory Conquista.fromJson(Map<String, dynamic> json) {
    return Conquista(
      nome: json['nome'] as String,
      descricao: json['descricao'] as String,
      desbloqueada: json['unlocked_at'] != null,
    );
  }
}
