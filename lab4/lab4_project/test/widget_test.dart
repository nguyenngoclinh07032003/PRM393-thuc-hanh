import 'package:flutter_test/flutter_test.dart';

import 'package:lab4_flutter_ui/main.dart';

void main() {
  testWidgets('Lab4App renders home screen', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const Lab4App());

    // Kiểm tra AppBar title hiển thị đúng
    expect(find.text('Lab 4 – Flutter UI Fundamentals'), findsOneWidget);

    // Kiểm tra 5 exercise item có trong danh sách
    expect(find.text('Exercise 1 – Core Widgets Demo'), findsOneWidget);
    expect(find.text('Exercise 2 – Input Controls Demo'), findsOneWidget);
    expect(find.text('Exercise 3 – Layout Demo'), findsOneWidget);
    expect(find.text('Exercise 4 – App Structure & Theme'), findsOneWidget);
    expect(find.text('Exercise 5 – Common UI Fixes'), findsOneWidget);
  });
}
