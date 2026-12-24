import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/reserva.dart';

/// Perfil de Arrendador - usado como composição em Jogador
/// Um Jogador pode ativar este perfil para também ser Arrendador
class PerfilArrendador {
  int noCampos;
  String iban;
  
  List<CampoPriv> camposPrivados = [];
  List<Reserva> reservas = [];
  
  // Métodos de pagamento aceites
  Map<String, dynamic> metodosPagamento = {};

  PerfilArrendador({
    this.noCampos = 0,
    required this.iban,
  });

  /// Create from backend JSON response
  factory PerfilArrendador.fromJson(Map<String, dynamic> json) {
    return PerfilArrendador(
      noCampos: json['no_campos'] as int? ?? 0,
      iban: json['iban'] as String? ?? '',
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'no_campos': noCampos,
      'iban': iban,
      'metodos_pagamento': metodosPagamento,
    };
  }

  // Gestão de métodos de pagamento
  void adicionarMetodoPagamento(String chave, String metodo) {
    metodosPagamento[chave] = metodo;
  }

  void removerMetodoPagamento(String chave) {
    metodosPagamento.remove(chave);
  }

  List obterMetodosPagamento() {
    return metodosPagamento.values.toList();
  }

  // Gestão de campos
  void adicionarCampoPrivado(CampoPriv campo) {
    camposPrivados.add(campo);
    noCampos = camposPrivados.length;
  }

  void removerCampoPrivado(CampoPriv campo) {
    camposPrivados.remove(campo);
    noCampos = camposPrivados.length;
  }

  @override
  String toString() {
    return 'PerfilArrendador{noCampos: $noCampos, iban: $iban}';
  }
}
