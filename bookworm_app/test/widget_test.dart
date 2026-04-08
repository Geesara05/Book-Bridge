import 'package:flutter_test/flutter_test.dart';
import 'package:bookworm_app/main.dart';

void main() {
  testWidgets('App launches correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const BookWormApp());
    expect(find.text('BookWorm'), findsOneWidget);
  });
}
