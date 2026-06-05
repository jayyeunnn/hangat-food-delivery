import 'package:flutter_test/flutter_test.dart';
import 'package:hangat_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App builds without crashing', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HangatApp()));
    expect(find.byType(HangatApp), findsOneWidget);
  });
}
