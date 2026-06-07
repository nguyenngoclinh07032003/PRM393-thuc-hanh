import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/main.dart';

void main() {
  testWidgets('HomeScreen renders movie list', (WidgetTester tester) async {
    await tester.pumpWidget(const MovieApp());

    // Kiểm tra AppBar title
    expect(find.text('Movies'), findsOneWidget);

    // Kiểm tra có ít nhất một phim trong danh sách
    expect(find.text('Dune: Part Two'), findsOneWidget);
    expect(find.text('Deadpool & Wolverine'), findsOneWidget);
  });
}
