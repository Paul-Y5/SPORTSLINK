import 'package:sports_link/models/campo.dart';

class CampoPub extends Campo {
  final String entidadePublicaResp;

  CampoPub.fromJson(super.json)
    : entidadePublicaResp = json['entidade_responsavel'] as String? ?? '',
      super.deJson();
}
