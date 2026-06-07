import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/weather_utils.dart';

// ─────────────────────────────────────────────
// WEATHER SCREEN – Main Screen
// ─────────────────────────────────────────────

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _searchController = TextEditingController();

  // FutureBuilder state
  Future<WeatherData>? _weatherFuture;

  // Search suggestions
  List<GeoLocation> _suggestions = [];
  bool _isSearching = false;
  bool _showSuggestions = false;

  // Thành phố mặc định khi mở app
  @override
  void initState() {
    super.initState();
    _loadDefaultCity();
  }

  void _loadDefaultCity() {
    _weatherFuture = _service.fetchWeather(
      latitude: 10.8231,
      longitude: 106.6297,
      cityName: 'Ho Chi Minh City',
      country: 'Vietnam',
    );
    _searchController.text = 'Ho Chi Minh City';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Tìm kiếm thành phố qua Geocoding API
  Future<void> _searchCity(String query) async {
    if (query.trim().length < 2) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final results = await _service.searchCity(query);
      setState(() {
        _suggestions = results;
        _showSuggestions = results.isNotEmpty;
        _isSearching = false;
      });
    } catch (_) {
      setState(() {
        _isSearching = false;
        _showSuggestions = false;
      });
    }
  }

  /// Người dùng chọn một địa điểm từ suggestions
  void _selectLocation(GeoLocation loc) {
    setState(() {
      _searchController.text = loc.name;
      _showSuggestions = false;
      _suggestions = [];
      _weatherFuture = _service.fetchWeather(
        latitude: loc.latitude,
        longitude: loc.longitude,
        cityName: loc.name,
        country: loc.country,
      );
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        setState(() => _showSuggestions = false);
      },
      child: Scaffold(
        body: FutureBuilder<WeatherData>(
          future: _weatherFuture,
          builder: (context, snapshot) {
            // Xác định gradient dựa trên weather code
            List<Color> gradient = [
              const Color(0xFF56CCF2),
              const Color(0xFF2F80ED),
            ];
            if (snapshot.hasData) {
              gradient = weatherGradient(
                snapshot.data!.current.weatherCode,
                isDay: snapshot.data!.current.isDay,
              );
            }

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // ── Search Bar ──
                    _buildSearchBar(),

                    // ── Suggestions Dropdown ──
                    if (_showSuggestions) _buildSuggestions(),

                    // ── Main Content ──
                    Expanded(
                      child: _buildContent(snapshot),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Search Bar ──────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white),
          onChanged: _searchCity,
          decoration: InputDecoration(
            hintText: 'Search city...',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
            prefixIcon:
                Icon(Icons.search, color: Colors.white.withOpacity(0.8)),
            suffixIcon: _isSearching
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  // ─── Suggestions list ────────────────────────
  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8)
          ],
        ),
        child: Column(
          children: _suggestions.map((loc) {
            return ListTile(
              dense: true,
              leading: const Icon(Icons.location_on,
                  color: Colors.indigo, size: 18),
              title: Text(loc.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(loc.displayName,
                  style: const TextStyle(fontSize: 12)),
              onTap: () => _selectLocation(loc),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ─── Main content switcher ────────────────────
  Widget _buildContent(AsyncSnapshot<WeatherData> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const _LoadingView();
    }
    if (snapshot.hasError) {
      return _ErrorView(
        message: snapshot.error.toString(),
        onRetry: () => setState(() {
          _weatherFuture = _service.fetchWeather(
            latitude: 10.8231,
            longitude: 106.6297,
            cityName: 'Ho Chi Minh City',
            country: 'Vietnam',
          );
        }),
      );
    }
    if (snapshot.hasData) {
      return _WeatherContent(data: snapshot.data!);
    }
    return const SizedBox.shrink();
  }
}

// ─────────────────────────────────────────────
// LOADING VIEW
// ─────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text('Fetching weather...',
              style: TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ERROR VIEW
// ─────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            const Text('Something went wrong',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              message.replaceAll('Exception: ', ''),
              style: TextStyle(color: Colors.white.withOpacity(0.8)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// WEATHER CONTENT – Khi có data
// ─────────────────────────────────────────────
class _WeatherContent extends StatelessWidget {
  final WeatherData data;

  const _WeatherContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final current = data.current;
    final recommendations = getRecommendations(
      temperature: current.temperature,
      windSpeed: current.windSpeed,
      precipitation: current.precipitation,
      weatherCode: current.weatherCode,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // ── City name + date ──
        _buildCityHeader(),
        const SizedBox(height: 8),

        // ── Main temperature card ──
        _buildMainTempCard(current),
        const SizedBox(height: 16),

        // ── Stats row: humidity, wind, feels like ──
        _buildStatsRow(current),
        const SizedBox(height: 20),

        // ── Purpose-driven Recommendations ──
        _buildSectionTitle('Today\'s Advice'),
        const SizedBox(height: 10),
        ...recommendations.map((a) => _buildAdviceCard(a)),
        const SizedBox(height: 20),

        // ── Hourly Forecast ──
        _buildSectionTitle('Hourly Forecast'),
        const SizedBox(height: 10),
        _buildHourlyForecast(data.hourlyForecast),
      ],
    );
  }

  Widget _buildCityHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.location_on, color: Colors.white70, size: 18),
        const SizedBox(width: 4),
        Text(
          '${data.cityName}, ${data.country}',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildMainTempCard(CurrentWeather current) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Emoji icon
          Text(
            weatherEmoji(current.weatherCode, isDay: current.isDay),
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 8),
          // Temperature
          Text(
            '${current.temperature.round()}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Description
          Text(
            weatherDescription(current.weatherCode),
            style: TextStyle(
                color: Colors.white.withOpacity(0.9), fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            'Feels like ${current.feelsLike.round()}°C',
            style: TextStyle(
                color: Colors.white.withOpacity(0.75), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(CurrentWeather current) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatCard(emoji: '💧', label: 'Humidity', value: '${current.humidity}%'),
        _StatCard(
            emoji: '💨',
            label: 'Wind',
            value: '${current.windSpeed.round()} km/h'),
        _StatCard(
            emoji: '🌧️',
            label: 'Precip',
            value: '${current.precipitation} mm'),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAdviceCard(WeatherAdvice advice) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(advice.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(advice.title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: advice.color,
                        fontSize: 15)),
                const SizedBox(height: 3),
                Text(advice.description,
                    style: const TextStyle(
                        color: Colors.black54, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyForecast(List<HourlyForecast> forecasts) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: forecasts.length,
        itemBuilder: (context, index) {
          final f = forecasts[index];
          return Container(
            width: 70,
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(f.hourLabel,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11)),
                Text(weatherEmoji(f.weatherCode),
                    style: const TextStyle(fontSize: 20)),
                Text('${f.temperature.round()}°',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STAT CARD WIDGET
// ─────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _StatCard(
      {required this.emoji, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.75), fontSize: 11)),
        ],
      ),
    );
  }
}
