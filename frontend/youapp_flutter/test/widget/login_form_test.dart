
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youapp_flutter/modules/auth/login_page.dart';

void main() {
  testWidgets('Login shows email field', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    expect(find.byKey(const Key('email')), findsOneWidget);
  });
}
