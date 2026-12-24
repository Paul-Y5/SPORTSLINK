import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/services/auth_service.dart';

import '../fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());

  test('renews an expired session once, before the requests that need it', () async {
    await signIn(validFor: const Duration(minutes: -1));
    final renewed = fakeToken(const Duration(minutes: 15));
    backend.routes['POST /api/auth/refresh'] =
        (_) => (200, {'access_token': renewed, 'refresh_token': 'refresh-2'});
    backend.routes['GET /api/reservas'] = (_) => (200, []);
    backend.routes['GET /api/amigos'] = (_) => (200, []);

    await backend.run(() => Future.wait([ApiService().getReservas(), ApiService().getAmigos()]));

    expect(backend.sent('POST', '/api/auth/refresh'), hasLength(1));
    expect(backend.sent('GET', '/api/reservas').single.headers['Authorization'], 'Bearer $renewed');
  });

  test('forgets the session when it can no longer be renewed', () async {
    await signIn(validFor: const Duration(minutes: -1));
    backend.routes['POST /api/auth/refresh'] = (_) => (401, {'detail': 'Invalid refresh token'});

    await expectLater(backend.run(() => ApiService().getReservas()), throwsA(isA<ApiException>()));
    expect(await AuthService().getRefreshToken(), isNull);
  });

  test('shows the reason given by the server, with accents', () async {
    await signIn();
    backend.routes['DELETE /api/reservas/1'] = (_) => (409, {'detail': 'Horário já reservado'});

    await expectLater(
      backend.run(() => ApiService().cancelReserva(1)),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Horário já reservado')),
    );
  });

  test('explains validation errors, which are not plain text', () async {
    await signIn();
    backend.routes['DELETE /api/reservas/1'] =
        (_) => (
          422,
          {
            'detail': [
              {
                'loc': ['body', 'email'],
                'msg': 'value is not a valid email address',
              },
            ],
          },
        );

    await expectLater(
      backend.run(() => ApiService().cancelReserva(1)),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Valor inválido em: email')),
    );
  });
}
