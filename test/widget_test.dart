// Test minimal de demarrage de l'application CalSanta.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricam_frontend/main.dart';

void main() {
  testWidgets('L\'application demarre sans erreur', (WidgetTester tester) async {
    await tester.pumpWidget(const CalSantaApp());
    expect(find.byType(CalSantaApp), findsOneWidget);
  });
}
