import 'package:flutter_test/flutter_test.dart';
import 'package:lab9_json_storage/main.dart';

void main() {
  testWidgets('Lab9App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const Lab9App());

    expect(find.text('Lab 9 – JSON & Local Storage'), findsOneWidget);
    expect(find.text('Lab 9.1 – Read JSON From Assets'), findsOneWidget);
    expect(find.text('Lab 9.2 – Local Storage Save & Load'), findsOneWidget);
    expect(find.text('Lab 9.3 – CRUD + Search Mini Database'), findsOneWidget);
  });
}
