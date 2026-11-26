import 'package:flutter_test/flutter_test.dart';
import 'package:bibliotheque/main.dart';

void main() {
  testWidgets('BibliothequeApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BibliothequeApp());
    expect(find.byType(BibliothequeApp), findsOneWidget);
  });
}
