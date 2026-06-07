import 'package:flutter_test/flutter_test.dart';
import 'package:lab6_responsive_ui/main.dart';

void main() {
  testWidgets('GenreScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const ResponsiveMovieApp());

    // Kiểm tra tiêu đề chính
    expect(find.text('Find a Movie'), findsOneWidget);

    // Kiểm tra có phim trong danh sách
    expect(find.text('Dune: Part Two'), findsOneWidget);
    expect(find.text('Oppenheimer'), findsOneWidget);
  });
}
