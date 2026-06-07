import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// WEATHER UTILS – WMO Weather Code helpers
// ─────────────────────────────────────────────

/// Trả về emoji icon theo WMO weather code
String weatherEmoji(int code, {bool isDay = true}) {
  if (code == 0) return isDay ? '☀️' : '🌙';
  if (code <= 2) return isDay ? '⛅' : '🌙';
  if (code == 3) return '☁️';
  if (code <= 49) return '🌫️'; // fog
  if (code <= 57) return '🌧️'; // drizzle
  if (code <= 67) return '🌧️'; // rain
  if (code <= 77) return '❄️'; // snow
  if (code <= 82) return '🌦️'; // showers
  if (code <= 86) return '🌨️'; // snow showers
  if (code <= 99) return '⛈️'; // thunderstorm
  return '🌡️';
}

/// Trả về mô tả tiếng Anh theo WMO code
String weatherDescription(int code) {
  if (code == 0) return 'Clear Sky';
  if (code <= 2) return 'Partly Cloudy';
  if (code == 3) return 'Overcast';
  if (code <= 45) return 'Foggy';
  if (code <= 49) return 'Depositing Rime Fog';
  if (code <= 55) return 'Drizzle';
  if (code <= 57) return 'Freezing Drizzle';
  if (code <= 65) return 'Rain';
  if (code <= 67) return 'Freezing Rain';
  if (code <= 75) return 'Snowfall';
  if (code <= 77) return 'Snow Grains';
  if (code <= 82) return 'Rain Showers';
  if (code <= 86) return 'Snow Showers';
  if (code <= 95) return 'Thunderstorm';
  if (code <= 99) return 'Thunderstorm with Hail';
  return 'Unknown';
}

/// Màu nền gradient theo điều kiện thời tiết
List<Color> weatherGradient(int code, {bool isDay = true}) {
  if (!isDay) {
    return [const Color(0xFF1a1a2e), const Color(0xFF16213e)];
  }
  if (code == 0) return [const Color(0xFF56CCF2), const Color(0xFF2F80ED)];
  if (code <= 2) return [const Color(0xFF74b9ff), const Color(0xFF0984e3)];
  if (code <= 3) return [const Color(0xFFb2bec3), const Color(0xFF636e72)];
  if (code <= 57) return [const Color(0xFF778ca3), const Color(0xFF4a6fa5)];
  if (code <= 67) return [const Color(0xFF6c5ce7), const Color(0xFFa29bfe)];
  if (code <= 77) return [const Color(0xFFdfe6e9), const Color(0xFFb2bec3)];
  if (code <= 99) return [const Color(0xFF2d3436), const Color(0xFF636e72)];
  return [const Color(0xFF56CCF2), const Color(0xFF2F80ED)];
}

// ─────────────────────────────────────────────
// PURPOSE-DRIVEN RECOMMENDATIONS
// ─────────────────────────────────────────────

class WeatherAdvice {
  final String emoji;
  final String title;
  final String description;
  final Color color;

  const WeatherAdvice({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
  });
}

/// Tạo danh sách gợi ý thực tế dựa trên dữ liệu thời tiết
List<WeatherAdvice> getRecommendations({
  required double temperature,
  required double windSpeed,
  required double precipitation,
  required int weatherCode,
}) {
  final List<WeatherAdvice> advice = [];
  final bool isRainy = weatherCode >= 51 || precipitation > 0.5;
  final bool isStormy = weatherCode >= 80;
  final bool isSnowy = weatherCode >= 71 && weatherCode <= 77;

  // Umbrella recommendation
  if (isRainy || isStormy) {
    advice.add(const WeatherAdvice(
      emoji: '☂️',
      title: 'Take an umbrella',
      description: 'Rain is expected. Don\'t get caught without one!',
      color: Color(0xFF6c5ce7),
    ));
  } else {
    advice.add(const WeatherAdvice(
      emoji: '🌂',
      title: 'No umbrella needed',
      description: 'No rain expected today. You\'re good to go!',
      color: Color(0xFF00b894),
    ));
  }

  // Outdoor activity
  if (isStormy) {
    advice.add(const WeatherAdvice(
      emoji: '🏠',
      title: 'Stay indoors',
      description: 'Thunderstorm conditions. Not safe to go out.',
      color: Color(0xFFd63031),
    ));
  } else if (isSnowy) {
    advice.add(const WeatherAdvice(
      emoji: '⛄',
      title: 'Bundle up for snow',
      description: 'Snow is falling! Wear warm layers outside.',
      color: Color(0xFF74b9ff),
    ));
  } else if (temperature > 32) {
    advice.add(const WeatherAdvice(
      emoji: '🥵',
      title: 'Too hot for outdoor sports',
      description: 'Heat index is high. Stay hydrated and avoid midday sun.',
      color: Color(0xFFe17055),
    ));
  } else if (temperature >= 18 && temperature <= 28 && !isRainy) {
    advice.add(const WeatherAdvice(
      emoji: '🚶',
      title: 'Nice weather for a walk',
      description: 'Pleasant temperature. Perfect for outdoor activities!',
      color: Color(0xFF00b894),
    ));
  } else if (temperature < 5) {
    advice.add(const WeatherAdvice(
      emoji: '🧥',
      title: 'Dress warmly',
      description: 'Very cold outside. Wear a heavy coat and layers.',
      color: Color(0xFF0984e3),
    ));
  } else {
    advice.add(const WeatherAdvice(
      emoji: '👕',
      title: 'Comfortable weather',
      description: 'Moderate conditions. Light jacket recommended.',
      color: Color(0xFF00cec9),
    ));
  }

  // Wind advisory
  if (windSpeed > 50) {
    advice.add(const WeatherAdvice(
      emoji: '💨',
      title: 'Strong winds',
      description: 'Wind speed above 50 km/h. Avoid cycling or umbrellas.',
      color: Color(0xFFfdcb6e),
    ));
  }

  return advice;
}
