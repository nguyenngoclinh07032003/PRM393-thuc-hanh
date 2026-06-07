import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_networking/main.dart';

void main() {
  testWidgets('Lab8App renders PostListScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const Lab8App());

    // Kiểm tra AppBar title hiển thị
    expect(find.text('Posts'), findsOneWidget);

    // Kiểm tra loading indicator xuất hiện khi đang fetch
    expect(find.text('Loading posts...'), findsOneWidget);
  });
}
