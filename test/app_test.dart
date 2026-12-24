import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/main.dart';

void main() {
  testWidgets('dates and times follow the Portuguese format', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => UserProvider(), child: const MyApp()),
    );
    await tester.pump();
    await tester.pump();

    final context = tester.element(find.byType(Scaffold).first);
    expect(const TimeOfDay(hour: 21, minute: 30).format(context), '21:30');
    expect(MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase(), 'cancelar');
  });
}
