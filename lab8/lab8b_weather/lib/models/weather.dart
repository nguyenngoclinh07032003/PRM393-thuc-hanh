// ─────────────────────────────────────────────
// MODEL – Weather Data
// API: Open-Meteo (https://open-meteo.com) – FREE, no API key
// ─────────────────────────────────────────────

/// Model chứa thông tin thời tiết hiện tại của một địa điểm
class CurrentWeather {
  final double temperature;       // °C
  final double feelsLike;         // °C (apparent temperature)
  final double windSpeed;         // km/h
  final int weatherCode;          // WMO weather code
  final int humidity;             // %
  final double precipitation;     // mm
  final bool isDay;               // ban ngày hay ban đêm

  const CurrentWeather({
    required this.temperature,
    required this.feelsLike,
    required this.windSpeed,
    required this.weatherCode,
    required this.humidity,
    required this.precipitation,
    required this.isDay,
  });

  /// Parse từ JSON response của Open-Meteo API
  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return CurrentWeather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      humidity: current['relative_humidity_2m'] as int,
      precipitation: (current['precipitation'] as num).toDouble(),
      isDay: (current['is_day'] as int) == 1,
    );
  }
}

/// Model cho từng giờ trong hourly forecast
class HourlyForecast {
  final String time;         // ISO 8601 time string
  final double temperature;  // °C
  final int weatherCode;
  final double precipitation; // mm

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitation,
  });

  factory HourlyForecast.fromJson({
    required String time,
    required double temperature,
    required int weatherCode,
    required double precipitation,
  }) {
    return HourlyForecast(
      time: time,
      temperature: temperature,
      weatherCode: weatherCode,
      precipitation: precipitation,
    );
  }

  /// Lấy giờ từ chuỗi ISO 8601 (vd: "2024-01-15T14:00" → "14:00")
  String get hourLabel {
    final parts = time.split('T');
    return parts.length > 1 ? parts[1] : time;
  }
}

/// Model kết hợp thông tin địa điểm + thời tiết
class WeatherData {
  final String cityName;
  final String country;
  final double latitude;
  final double longitude;
  final CurrentWeather current;
  final List<HourlyForecast> hourlyForecast; // 24 giờ tới

  const WeatherData({
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.current,
    required this.hourlyForecast,
  });
}

/// Model kết quả tìm kiếm địa điểm từ Geocoding API
class GeoLocation {
  final String name;
  final String country;
  final String? admin1; // tỉnh/thành
  final double latitude;
  final double longitude;

  const GeoLocation({
    required this.name,
    required this.country,
    this.admin1,
    required this.latitude,
    required this.longitude,
  });

  factory GeoLocation.fromJson(Map<String, dynamic> json) {
    return GeoLocation(
      name: json['name'] as String,
      country: json['country'] as String? ?? '',
      admin1: json['admin1'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  /// Hiển thị đầy đủ tên địa điểm
  String get displayName {
    final parts = [name, if (admin1 != null) admin1!, country]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.join(', ');
  }
}
