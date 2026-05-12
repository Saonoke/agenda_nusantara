import 'package:flutter_test/flutter_test.dart';
import 'package:agenda_nusantara/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(AgendaNusantaraApp());
    expect(find.text('Agenda Nusantara'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
