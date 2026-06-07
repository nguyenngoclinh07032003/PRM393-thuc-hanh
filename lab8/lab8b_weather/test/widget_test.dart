import 'package:flutter_test/flutter_test.dart';
import 'package:lab8b_weather/main.dart';

void main() {
  testWidgets('WeatherApp renders WeatherScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherApp());

    // Search bar hiển thị
    expect(find.text('Search city...'), findsOneWidget);

    // Loading indicator xuất hiện khi đang fetch
    expect(find.text('Fetching weather...'), findsOneWidget);
  });
}
