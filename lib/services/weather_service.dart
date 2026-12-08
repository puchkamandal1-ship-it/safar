import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/cities.dart';

/// Ek din ka mausam — Open-Meteo se (free, bina API key).
class WeatherDay {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final int code;

  const WeatherDay({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.code,
  });

  String get emoji {
    if (code == 0) return '☀️';
    if (code == 1 || code == 2) return '⛅';
    if (code == 3) return '☁️';
    if (code == 45 || code == 48) return '🌫️';
    if (code >= 51 && code <= 57) return '🌦️';
    if (code >= 61 && code <= 67) return '🌧️';
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) return '❄️';
    if (code == 80 || code == 81) return '🌦️';
    if (code == 82) return '🌧️';
    if (code >= 95) return '⛈️';
    return '🌤️';
  }

  String get label {
    if (code == 0) return 'Saaf';
    if (code == 1 || code == 2) return 'Halka badal';
    if (code == 3) return 'Badal';
    if (code == 45 || code == 48) return 'Kohra';
    if (code >= 51 && code <= 57) return 'Halki barish';
    if (code >= 61 && code <= 67) return 'Barish';
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return 'Barf';
    }
    if (code == 80 || code == 81) return 'Halkish barish';
    if (code == 82) return 'Tez barish';
    if (code >= 95) return 'Garaj-barsaat';
    return 'Mausam';
  }

  bool get isRainy =>
      (code >= 51 && code <= 67) ||
      code == 80 ||
      code == 81 ||
      code == 82 ||
      code >= 95;
}

String weatherDateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class WeatherService {
  /// Shehar ka 16 din ka forecast lauta hai, key = `yyyy-MM-dd`.
  /// Internet na ho ya error ho to khali map wapas aata hai.
  static Future<Map<String, WeatherDay>> fetch(CityInfo city) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${city.lat}&longitude=${city.lon}'
        '&daily=temperature_2m_max,temperature_2m_min,weather_code'
        '&timezone=Asia%2FKolkata&forecast_days=16',
      );
      final response = await http
          .get(uri, headers: {'User-Agent': 'SafarTripPlanner/1.0'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return {};
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return {};
      final daily = decoded['daily'];
      if (daily is! Map<String, dynamic>) return {};
      final times = daily['time'];
      final maxima = daily['temperature_2m_max'];
      final minima = daily['temperature_2m_min'];
      final codes = daily['weather_code'];
      if (times is! List ||
          maxima is! List ||
          minima is! List ||
          codes is! List) {
        return {};
      }
      final result = <String, WeatherDay>{};
      for (var i = 0; i < times.length && i < maxima.length; i++) {
        final date = DateTime.tryParse('${times[i]}');
        if (date == null) continue;
        result[weatherDateKey(date)] = WeatherDay(
          date: date,
          minTemp: (minima[i] as num?)?.toDouble() ?? 0,
          maxTemp: (maxima[i] as num?)?.toDouble() ?? 0,
          code: (codes[i] as num?)?.toInt() ?? 0,
        );
      }
      return result;
    } catch (_) {
      return {};
    }
  }
}
