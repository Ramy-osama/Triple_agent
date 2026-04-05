import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:triple_agent/app.dart';

void main() {
  testWidgets('App launches with title screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: TripleAgentApp()),
    );
    expect(find.text('TRIPLE\nAGENT!'), findsOneWidget);
  });
}
