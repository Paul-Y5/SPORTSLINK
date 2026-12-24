class Conquista {
  final String nome;
  final String descricao;

  const Conquista({required this.nome, required this.descricao});

  factory Conquista.fromJson(Map<String, dynamic> json) =>
      Conquista(nome: json['nome'] as String, descricao: json['descricao'] as String);
}
