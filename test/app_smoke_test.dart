import 'package:flutter_test/flutter_test.dart';
import 'package:mercatto/main.dart';

void main() {
  testWidgets('MainApp renders the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.text('Hello World!'), findsOneWidget);
  });
}
