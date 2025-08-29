import 'package:flutter_test/flutter_test.dart';
import 'package:youapp_flutter/main.dart'; // berisi class YouApp

void main() {
  testWidgets('Menampilkan layar Login', (WidgetTester tester) async {
    // Render root app
    await tester.pumpWidget(const YouApp());

    // Pastikan elemen di login page muncul
    expect(find.text('Welcome back 👋'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
