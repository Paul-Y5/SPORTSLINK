import 'package:sports_link/models/campo_priv.dart';

/// Minutes since midnight for "HH:MM".
int paraMinutos(String hora) =>
    int.parse(hora.substring(0, 2)) * 60 + int.parse(hora.substring(3, 5));

String paraHora(int minutos) =>
    '${(minutos ~/ 60).toString().padLeft(2, '0')}:${(minutos % 60).toString().padLeft(2, '0')}';

/// A time at which a booking can start, and for how many hours at most.
class VagaInicio {
  final String inicio;
  final int maxHoras;
  final double precoPorHora;

  const VagaInicio(this.inicio, this.maxHoras, this.precoPorHora);

  String fim(int horas) => paraHora(paraMinutos(inicio) + horas * 60);
}

/// Start times still free in a day, hour by hour from opening time.
///
/// [ocupadas] are the (start, end) of existing bookings. [depoisDe] hides the hours that already
/// passed, for today.
List<VagaInicio> vagasDoDia(
  List<Disponibilidade> horarios,
  List<(String, String)> ocupadas, {
  String? depoisDe,
}) {
  bool livre(int inicio) =>
      !ocupadas.any((o) => paraMinutos(o.$1) < inicio + 60 && paraMinutos(o.$2) > inicio);

  final vagas = <VagaInicio>[];
  for (final horario in horarios) {
    final fecho = paraMinutos(horario.fecho);
    for (var inicio = paraMinutos(horario.abertura); inicio + 60 <= fecho; inicio += 60) {
      if (depoisDe != null && inicio <= paraMinutos(depoisDe)) continue;
      var horas = 0;
      while (inicio + (horas + 1) * 60 <= fecho && livre(inicio + horas * 60)) {
        horas++;
      }
      if (horas > 0) vagas.add(VagaInicio(paraHora(inicio), horas, horario.preco));
    }
  }
  return vagas;
}
