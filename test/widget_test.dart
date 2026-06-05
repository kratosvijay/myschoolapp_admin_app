import 'package:flutter_test/flutter_test.dart';
import 'package:school_admin_app/main.dart';

void main() {
  testWidgets('AdminApp mount smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminApp());
  });
}
