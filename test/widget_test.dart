import 'package:flutter_test/flutter_test.dart';
import 'package:ncm26/main.dart';

void main() {
  testWidgets('App builds without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const CricketManagerApp());
  });
}
