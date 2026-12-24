import 'package:flutter/material.dart';
import 'package:sports_link/models/desportos.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/models/msg.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/models/perfil_arrendador.dart';
import 'package:sports_link/models/ponto.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/utilizador.dart';

// PONTOS
final List<Ponto> mockPontos = [
  Ponto(id: 1, latitude: 38.7169, longitude: -9.1399), // Lisboa
  Ponto(id: 2, latitude: 41.1496, longitude: -8.6109), // Porto
  Ponto(id: 3, latitude: 40.6405, longitude: -8.6538), // Aveiro
  Ponto(id: 4, latitude: 41.263184, longitude: -7.584726), // Vila Real
  Ponto(id: 5, latitude: 39.7445, longitude: -8.8077), // Leiria
  Ponto(id: 6, latitude: 38.5244, longitude: -8.8926), // Setúbal
];

// CAMPOS
final List<Campo> mockCampos = [
  CampoPub(
    id: 1,
    idPonto: 1,
    idMapa: 1,
    nome: 'Campo Municipal de Lisboa',
    comprimento: 100.0,
    largura: 60.0,
    ocupado: false,
    descricao: 'Campo público em Lisboa.',
    ponto: mockPontos[0],
    entidadePublicaResp: 'Câmara de Lisboa',
  ),
  CampoPub(
    id: 2,
    idPonto: 2,
    idMapa: 1,
    nome: 'Campo Municipal do Porto',
    comprimento: 90.0,
    largura: 55.0,
    ocupado: true,
    descricao: 'Campo público no Porto.',
    ponto: mockPontos[1],
    entidadePublicaResp: 'Câmara do Porto',
  ),
  CampoPriv(
    id: 3,
    idPonto: 3,
    idMapa: 1,
    idArrendador: 1,
    nome: 'Campo Privado Aveiro',
    comprimento: 80.0,
    largura: 50.0,
    ocupado: false,
    descricao: 'Campo privado em Aveiro.',
    ponto: mockPontos[2],
    preco: 25.0,
    diasFuncionamento: {
      'Segunda': [TimeOfDay(hour: 9, minute: 0), TimeOfDay(hour: 22, minute: 0)],
      'Terça': [TimeOfDay(hour: 9, minute: 0), TimeOfDay(hour: 22, minute: 0)],
      'Quarta': [TimeOfDay(hour: 9, minute: 0), TimeOfDay(hour: 22, minute: 0)],
    },
  ),
  CampoPriv(
    id: 4,
    idPonto: 4,
    idMapa: 1,
    idArrendador: 2,
    nome: 'Campo Vila Real',
    comprimento: 70.0,
    largura: 45.0,
    ocupado: false,
    descricao: 'Campo privado em Vila Real.',
    ponto: mockPontos[3],
    preco: 20.0,
    diasFuncionamento: {
      'Segunda': [TimeOfDay(hour: 10, minute: 0), TimeOfDay(hour: 20, minute: 0)],
      'Sexta': [TimeOfDay(hour: 10, minute: 0), TimeOfDay(hour: 20, minute: 0)],
    },
  ),
  CampoPub(
    id: 5,
    idPonto: 5,
    idMapa: 1,
    nome: 'Campo de Leiria',
    comprimento: 95.0,
    largura: 58.0,
    ocupado: true,
    descricao: 'Campo público em Leiria.',
    ponto: mockPontos[4],
    entidadePublicaResp: 'Câmara de Leiria',
    partidaEmCurso: true,
  ),
  CampoPub(
    id: 6,
    idPonto: 6,
    idMapa: 1,
    nome: 'Campo de Setúbal',
    comprimento: 100.0,
    largura: 60.0,
    ocupado: false,
    descricao: 'Campo público em Setúbal.',
    ponto: mockPontos[5],
    entidadePublicaResp: 'Câmara de Setúbal',
  ),
];

// UTILIZADORES (Jogadores, alguns com perfil de Arrendador)
final Map<int, Utilizador> mockUsers = {
  // Jogador que também é Arrendador
  1: Jogador(
    id: 1,
    nome: 'João Silva',
    email: 'joao.silva@example.com',
    numTele: '912345678',
    nacionalidade: 'Português',
    dataNascimento: DateTime(1988, 5, 15),
    descricao: 'Jogador e arrendador experiente.',
    nivel: 2.0,
    xp: 200,
    createdAt: DateTime.now(),
    perfilArrendador: PerfilArrendador(iban: 'PT50123456789012345678901')
      ..noCampos = 2
      ..adicionarMetodoPagamento('1', 'Cartão de Crédito')
      ..adicionarMetodoPagamento('2', 'MB Way'),
  )..setAltura(1.78)..setPeso(75.0),
  
  // Outro Jogador+Arrendador
  2: Jogador(
    id: 2,
    nome: 'Ana Costa',
    email: 'ana.costa@example.com',
    numTele: '915678901',
    nacionalidade: 'Moçambicana',
    dataNascimento: DateTime(1986, 3, 20),
    descricao: 'Gestora de campos.',
    nivel: 3.0,
    xp: 450,
    createdAt: DateTime.now(),
    perfilArrendador: PerfilArrendador(iban: 'PT50556677889012345678901')
      ..noCampos = 2
      ..adicionarMetodoPagamento('1', 'Transferência Bancária'),
  )..setAltura(1.65)..setPeso(58.0),

  // Jogadores normais
  3: Jogador(
    id: 3,
    nome: 'Maria Oliveira',
    email: 'maria.oliveira@example.com',
    numTele: '913456789',
    nacionalidade: 'Angolana',
    dataNascimento: DateTime(1998, 1, 1),
    descricao: 'Jogadora de futebol amadora.',
    createdAt: DateTime.now(),
    nivel: 5,
    isInPartida: true,
    isOnline: true,
  )..setAltura(1.70)..setPeso(65.0)..adicionarDesporto(Desportos.futebol),
    
  4: Jogador(
    id: 4,
    nome: 'Carlos Santos',
    email: 'carlos.santos@example.com',
    numTele: '914567890',
    nacionalidade: 'Angolano',
    dataNascimento: DateTime(1980, 1, 1),
    descricao: 'Jogador experiente.',
    createdAt: DateTime.now(),
    nivel: 7,
    isInPartida: true,
    isOnline: true,
  )..setAltura(1.85)..setPeso(80.0),

  5: Jogador(
    id: 5,
    nome: 'Pedro Almeida',
    email: 'pedro@example.pt',
    numTele: '916789012',
    nacionalidade: 'Angolano',
    dataNascimento: DateTime(1995, 1, 1),
    descricao: 'Jogador amador.',
    createdAt: DateTime.now(),
    nivel: 4,
    isInPartida: true,
    isOnline: true,
  )..setAltura(1.80)..setPeso(75.0),

  6: Jogador(
    id: 6,
    nome: 'Luís Ferreira',
    email: 'luisF@example.pt',
    numTele: '917890123',
    nacionalidade: 'Angolano',
    dataNascimento: DateTime(1993, 1, 1),
    descricao: 'Jogador de basquetebol.',
    createdAt: DateTime.now(),
    nivel: 6,
    isInPartida: true,
    isOnline: true,
  )..setAltura(1.90)..setPeso(85.0),
  
  9: Jogador(
    id: 9,
    nome: 'Ana Luis',
    email: 'anaL@example.pt',
    numTele: '918901234',
    nacionalidade: 'Angolana',
    dataNascimento: DateTime(2003, 1, 1),
    descricao: 'Voleibol.',
    createdAt: DateTime.now(),
    nivel: 3,
    isInPartida: false,
    isOnline: false,
  )..setAltura(1.75)..setPeso(60.0),
    
  11: Jogador(
    id: 11,
    nome: 'Tomás Floro Silva',
    email: 'tfs@example.com',
    numTele: '919876543',
    nacionalidade: 'Português',
    dataNascimento: DateTime(2001, 1, 1),
    descricao: 'Jogador de Futebol.',
    createdAt: DateTime.now(),
    nivel: 1,
    isInPartida: false,
    isOnline: false,
  )..setAltura(1.80)..setPeso(75.0),
};

// PARTIDAS
List<Partida> mockPartidas = [
  Partida(
    id: 1,
    campoId: 5,
    dataHora: DateTime.now().subtract(const Duration(minutes: 10)),
    duracao: 40,
    campo: mockCampos[4], // Campo de Leiria (index 4)
    resultado: '0:0',
    jogadores: [
      mockUsers[3] as Jogador,
      mockUsers[4] as Jogador,
      mockUsers[5] as Jogador,
      mockUsers[6] as Jogador,
    ],
    estado: EstadoPartida.andamento,
    tipo: TipoPartida.publica,
  ),
];

enum LoginResult { success, wrongPassword, userNotFound }

/// Login function - deprecated, use ApiService.login instead
LoginResult verificarLogin(String email, String password, {StringBuffer? userId}) {
  // Mock login removed - use API service for real authentication
  return LoginResult.userNotFound;
}

/// Associa campos privados aos jogadores com perfil de arrendador
void adicionarCamposAosArrendadores() {
  for (var campo in mockCampos) {
    if (campo is CampoPriv) {
      final user = mockUsers[campo.idArrendador];
      if (user is Jogador && user.perfilArrendador != null) {
        if (!user.perfilArrendador!.camposPrivados.contains(campo)) {
          user.perfilArrendador!.adicionarCampoPrivado(campo);
        }
      }
    }
  }
}

TimeOfDay getTimeMinusTenMinutes() {
  final now = DateTime.now();
  final updated = now.subtract(const Duration(minutes: 10));
  return TimeOfDay(hour: updated.hour, minute: updated.minute);
}

void adicionarMsg(Msg msg, int idPartida) {
  if (mockPartidas.isNotEmpty && idPartida < mockPartidas.length) {
    final partida = mockPartidas[idPartida];
    partida.chat ??= [];
    partida.chat!.add(msg);
  }
}
