import 'package:facial_filter_app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FacialFilterApp());
    await tester.pumpAndSettle();

    expect(find.text('Facial Filter App'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });
}
