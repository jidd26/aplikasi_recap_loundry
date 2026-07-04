import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_loundry/main.dart';


void main() {
  testWidgets('CleanRecap app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CleanRecapApp());
    expect(find.text('CleanRecap'), findsOneWidget);
  });
}
