
import 'package:flutter_test/flutter_test.dart';
import 'package:edumanageapk/main.dart';

void main() {
  testWidgets('EduManage app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const EduManageApp());
    expect(find.text('EduManage'), findsOneWidget);
  });
}
