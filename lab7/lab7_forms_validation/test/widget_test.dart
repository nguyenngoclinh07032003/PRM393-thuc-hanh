import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_forms_validation/main.dart';

void main() {
  testWidgets('SignupScreen renders all fields', (WidgetTester tester) async {
    await tester.pumpWidget(const SignupApp());

    expect(find.text('Create Account'), findsWidgets);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });
}
