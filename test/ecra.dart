import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/main.dart';
import 'package:sports_link/models/jogador.dart';

import 'fake_backend.dart';

/// One screen with the app's theme, language and providers, signed in as player 7.
Widget ecra(Widget home) => Fornecedores(
  utilizador: UserProvider()..setUser(Jogador.fromJson(profileJson())),
  child: MyApp(home: home),
);

/// A phone in portrait, tall enough for whole forms.
void telemovel(WidgetTester tester, {double height = 1400}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(400, height);
  addTearDown(tester.view.reset);
}

/// Some widgets animate forever, so pumpAndSettle would not end.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}
