import 'package:flutter_test/flutter_test.dart';

import 'package:reelgood/main.dart';

void main() {
  testWidgets('Welcome screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Découvrez Votre Prochaine Histoire Préférée'), findsOneWidget);
  });
}
