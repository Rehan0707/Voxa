import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voxa/app/voxa_app.dart';

void main() {
  testWidgets('renders Voxa splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoxaApp()));
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.text('Voxa'), findsOneWidget);
    expect(find.text('Your Voice. Your AI.'), findsOneWidget);
  });
}
