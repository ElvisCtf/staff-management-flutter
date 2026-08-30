import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/main.dart';

void main() {
  testWidgets('app boots without crashing', (tester) async {
    await tester.pumpWidget(const StaffManagementApp());
    expect(find.text('Staff Management'), findsOneWidget);
  });
}
