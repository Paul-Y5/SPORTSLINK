import 'package:sports_link/models/reserva.dart';
import 'package:sports_link/services/api_service.dart';

typedef ReservaComCampo = ({Reserva reserva, String campo});

/// The user's bookings with the name of each field, which the bookings list does not have.
Future<List<ReservaComCampo>> carregarReservas() async {
  final api = ApiService();
  final reservas = [for (final json in await api.getReservas()) Reserva.fromJson(json)];
  final ids = {for (final r in reservas) r.campoId}.toList();
  final campos = await Future.wait(ids.map(api.getCampo));
  final nomes = {for (final c in campos) c['id']: c['nome'] as String};
  return [for (final r in reservas) (reserva: r, campo: nomes[r.campoId] ?? 'Campo')];
}
