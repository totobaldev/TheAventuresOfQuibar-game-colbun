// Test básico para The Adventures Of Quíbar
//
// Para realizar pruebas de widgets, usa WidgetTester del paquete flutter_test.

import 'package:flutter_test/flutter_test.dart';
import 'package:the_adventures_of_quibar/main.dart';

void main() {
  testWidgets('Quibar app smoke test', (WidgetTester tester) async {
    // Construir la app
    await tester.pumpWidget(const QuibarApp());

    // Verificar que la app se inicia (no crashea)
    expect(find.byType(QuibarApp), findsOneWidget);
  });
}
