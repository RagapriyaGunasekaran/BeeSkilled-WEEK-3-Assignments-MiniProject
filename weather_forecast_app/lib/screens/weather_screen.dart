import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ── API Key ──
const String apiKey = '00f11b060519f2d4ad2789a0adfd0995';

// ── Weather Theme Model ──
class WeatherTheme {
  final List<Color> colors;
  final Color orb1;
  final Color orb2;
  final String emoji;

  WeatherTheme({
    required this.colors,
    required this.orb1,
    required this.orb2,
    required this.emoji,
  });

  factory WeatherTheme.defaultTheme() => WeatherTheme(
        colors: const [Color(0xFF0f0c29), Color(0xFF302b63), Color(0xFF24243e)],
        orb1: const Color(0xFFA78BFA),
        orb2: const Color(0xFF818CF8),
        emoji: '🌤️',
      );
}

// ── Weather Model ──
class WeatherData {
  final String city;
  final int tempC;
  final int feelsLike;
  final int humidity;
  final int windSpeed;
  final int visibility;
  final String description;
  final String icon;
  final List<ForecastDay> forecast;

  WeatherData({
    required this.city,
    required this.tempC,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.description,
    required this.icon,
    required this.forecast,
  });
}

// ── Forecast Model ──
class ForecastDay {
  final String day;
  final int maxTemp;
  final int minTemp;
  final String description;

  ForecastDay({
    required this.day,
    required this.maxTemp,
    required this.minTemp,
    required this.description,
  });
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _searchController = TextEditingController();
  WeatherData? _weather;
  bool _isLoading = false;
  String? _error;
  String _city = 'Dindigul';

  @override
  void initState() {
    super.initState();
    _fetchWeather(_city);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Fetch Weather ──
  Future<void> _fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Current Weather
      final currentUrl =
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';

      final currentRes = await http
          .get(Uri.parse(currentUrl))
          .timeout(const Duration(seconds: 10));

      if (currentRes.statusCode == 200) {
        final data = jsonDecode(currentRes.body);

        // Forecast
        final forecastUrl =
            'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric&cnt=24';

        final forecastRes = await http.get(Uri.parse(forecastUrl));
        List<ForecastDay> forecastList = [];

        if (forecastRes.statusCode == 200) {
          final fData = jsonDecode(forecastRes.body);
          final List items = fData['list'];

          // Group by day
          final Map<String, List> grouped = {};
          for (final item in items) {
            final date = DateTime.parse(item['dt_txt']);
            final dayKey = '${date.year}-${date.month}-${date.day}';
            grouped.putIfAbsent(dayKey, () => []).add(item);
          }

          const dayNames = ['Today', 'Tomorrow', 'Day 3'];
          int i = 0;
          for (final entry in grouped.entries.take(3)) {
            final dayItems = entry.value;
            final maxTemp = dayItems
                .map((d) => (d['main']['temp_max'] as num).toDouble())
                .reduce((a, b) => a > b ? a : b);
            final minTemp = dayItems
                .map((d) => (d['main']['temp_min'] as num).toDouble())
                .reduce((a, b) => a < b ? a : b);
            forecastList.add(ForecastDay(
              day: dayNames[i],
              maxTemp: maxTemp.round(),
              minTemp: minTemp.round(),
              description: dayItems[0]['weather'][0]['description'],
            ));
            i++;
          }
        }

        setState(() {
          _weather = WeatherData(
            city:        data['name'],
            tempC:       (data['main']['temp'] as num).round(),
            feelsLike:   (data['main']['feels_like'] as num).round(),
            humidity:    data['main']['humidity'],
            windSpeed:   ((data['wind']['speed'] as num) * 3.6).round(),
            visibility:  ((data['visibility'] as num) / 1000).round(),
            description: data['weather'][0]['description'],
            icon:        data['weather'][0]['icon'],
            forecast:    forecastList,
          );
          _city = city;
          _isLoading = false;
        });
      } else if (currentRes.statusCode == 401) {
        setState(() {
          _error = 'API key not yet activated.\nPlease wait a few minutes and try again.';
          _isLoading = false;
        });
      } else if (currentRes.statusCode == 404) {
        setState(() {
          _error = 'City not found. Please try again.';
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load weather. Try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Check your internet connection.';
        _isLoading = false;
      });
    }
  }

  // ── Get Theme by description + icon ──
  WeatherTheme _getTheme(String? desc, {String? icon}) {
    if (desc == null) return WeatherTheme.defaultTheme();
    final d = desc.toLowerCase();
    final isNight = icon?.endsWith('n') ?? false;

    if (d.contains('clear') || d.contains('sunny')) {
      return isNight
          ? WeatherTheme(
              colors: const [Color(0xFF020617), Color(0xFF0f172a), Color(0xFF1e1b4b)],
              orb1: const Color(0xFFA78BFA),
              orb2: const Color(0xFFC4B5FD),
              emoji: '🌙',
            )
          : WeatherTheme(
              colors: const [Color(0xFFf59e0b), Color(0xFFef4444), Color(0xFFb45309)],
              orb1: const Color(0xFFfde68a),
              orb2: const Color(0xFFfca5a5),
              emoji: '☀️',
            );
    } else if (d.contains('thunder') || d.contains('storm')) {
      return WeatherTheme(
        colors: const [Color(0xFF0f0f1a), Color(0xFF1a1a2e), Color(0xFF312e81)],
        orb1: const Color(0xFF4f46e5),
        orb2: const Color(0xFF7c3aed),
        emoji: '⛈️',
      );
    } else if (d.contains('snow') || d.contains('sleet') || d.contains('ice')) {
      return WeatherTheme(
        colors: const [Color(0xFF0c4a6e), Color(0xFF0ea5e9), Color(0xFF38bdf8)],
        orb1: const Color(0xFFbae6fd),
        orb2: const Color(0xFFe0f2fe),
        emoji: '❄️',
      );
    } else if (d.contains('rain') || d.contains('drizzle') || d.contains('shower')) {
      return WeatherTheme(
        colors: const [Color(0xFF1e3a5f), Color(0xFF2563eb), Color(0xFF1e40af)],
        orb1: const Color(0xFF3b82f6),
        orb2: const Color(0xFF93c5fd),
        emoji: '🌧️',
      );
    } else if (d.contains('mist') || d.contains('fog') ||
        d.contains('haze') || d.contains('smoke')) {
      return WeatherTheme(
        colors: const [Color(0xFF292524), Color(0xFF57534e), Color(0xFF78716c)],
        orb1: const Color(0xFFd6d3d1),
        orb2: const Color(0xFFe7e5e4),
        emoji: '🌫️',
      );
    } else if (d.contains('overcast') || d.contains('broken')) {
      return WeatherTheme(
        colors: const [Color(0xFF374151), Color(0xFF6b7280), Color(0xFF4b5563)],
        orb1: const Color(0xFF9ca3af),
        orb2: const Color(0xFFd1d5db),
        emoji: '☁️',
      );
    } else if (d.contains('cloud') || d.contains('partly')) {
      return isNight
          ? WeatherTheme(
              colors: const [Color(0xFF1e1b4b), Color(0xFF312e81), Color(0xFF1e3a5f)],
              orb1: const Color(0xFF818cf8),
              orb2: const Color(0xFF93c5fd),
              emoji: '🌤️',
            )
          : WeatherTheme(
              colors: const [Color(0xFF0369a1), Color(0xFF0ea5e9), Color(0xFF38bdf8)],
              orb1: const Color(0xFFbae6fd),
              orb2: const Color(0xFFfde68a),
              emoji: '⛅',
            );
    }
    return WeatherTheme.defaultTheme();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _getTheme(_weather?.description, icon: _weather?.icon);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: theme.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // ── Orb 1 ──
            Positioned(
              top: -30, right: -20,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                width: 200, height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.orb1.withOpacity(0.3),
                ),
              ),
            ),
            // ── Orb 2 ──
            Positioned(
              bottom: 80, left: -30,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                width: 160, height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.orb2.withOpacity(0.2),
                ),
              ),
            ),
            // ── Content ──
            SafeArea(
              child: _isLoading
                  ? _buildLoading()
                  : _error != null
                      ? _buildError()
                      : _buildWeather(theme),
            ),
          ],
        ),
      ),
    );
  }

  // ── Loading ──
  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text('Fetching weather...',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  // ── Error ──
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Text('⚠️', style: TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Oops!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => _fetchWeather(_city),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFA78BFA)],
                  ),
                ),
                child: const Text('Try Again',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main Weather UI ──
  Widget _buildWeather(WeatherTheme theme) {
    final w = _weather!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [

          // ── Search Bar ──
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search city...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white38),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white70),
                  onPressed: () {
                    if (_searchController.text.trim().isNotEmpty) {
                      _fetchWeather(_searchController.text.trim());
                      _searchController.clear();
                    }
                  },
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onSubmitted: (val) {
                if (val.trim().isNotEmpty) {
                  _fetchWeather(val.trim());
                  _searchController.clear();
                }
              },
            ),
          ),

          const SizedBox(height: 28),

          // ── City Name ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(w.city,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14)),
            ],
          ),

          const SizedBox(height: 10),

          // ── Weather Emoji ──
          Text(theme.emoji, style: const TextStyle(fontSize: 80)),

          // ── Temperature ──
          Text(
            '${w.tempC}°C',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 60,
                fontWeight: FontWeight.w300),
          ),

          // ── Description ──
          Text(
            w.description[0].toUpperCase() + w.description.substring(1),
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),

          const SizedBox(height: 4),

          Text('Feels like ${w.feelsLike}°C',
              style: const TextStyle(
                  color: Colors.white38, fontSize: 13)),

          const SizedBox(height: 24),

          // ── Stats Row ──
          Row(
            children: [
              _StatCard('💧', '${w.humidity}%', 'Humidity'),
              const SizedBox(width: 10),
              _StatCard('💨', '${w.windSpeed} km/h', 'Wind'),
              const SizedBox(width: 10),
              _StatCard('👁️', '${w.visibility} km', 'Visibility'),
            ],
          ),

          const SizedBox(height: 20),

          // ── High / Low ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [
                  const Text('⬆️ High',
                      style: TextStyle(
                          color: Colors.white54, fontSize: 12)),
                  Text(
                    w.forecast.isNotEmpty
                        ? '${w.forecast[0].maxTemp}°C'
                        : '--',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                ]),
                Container(width: 1, height: 30, color: Colors.white24),
                Column(children: [
                  const Text('⬇️ Low',
                      style: TextStyle(
                          color: Colors.white54, fontSize: 12)),
                  Text(
                    w.forecast.isNotEmpty
                        ? '${w.forecast[0].minTemp}°C'
                        : '--',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                ]),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── 3-Day Forecast ──
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('3-DAY FORECAST',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    letterSpacing: 1.1)),
          ),
          const SizedBox(height: 10),

          Column(
            children: w.forecast.map((f) {
              final fTheme = _getTheme(f.description);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(f.day,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ),
                    Text(fTheme.emoji,
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        f.description[0].toUpperCase() +
                            f.description.substring(1),
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      ),
                    ),
                    Text('${f.maxTemp}°',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(width: 6),
                    Text('${f.minTemp}°',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 13)),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // ── Footer ──
          Text(
            'Powered by OpenWeatherMap',
            style: TextStyle(
                color: Colors.white.withOpacity(0.2), fontSize: 11),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// ── Stat Card Widget ──
class _StatCard extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  const _StatCard(this.emoji, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}