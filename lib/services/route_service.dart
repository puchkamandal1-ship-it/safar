import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/cities.dart';
import '../models/trip.dart';

class ResolvedLeg {
  final CityInfo fromCity;
  final CityInfo toCity;
  final double distanceKm;
  final bool live;
  final bool isReturn;

  const ResolvedLeg({
    required this.fromCity,
    required this.toCity,
    required this.distanceKm,
    required this.live,
    this.isReturn = false,
  });
}

class ResolvedTrip {
  final CityInfo origin;
  final List<CityInfo> stops;
  final List<ResolvedLeg> legs;

  const ResolvedTrip({
    required this.origin,
    required this.stops,
    required this.legs,
  });

  bool get anyLive => legs.any((l) => l.live);
  double get totalKm => legs.fold(0.0, (sum, l) => sum + l.distanceKm);
}

/// Multi-city route resolve karta hai:
/// 1. Built-in city list se coordinates (offline, instant).
/// 2. Internet ho to OSRM se har leg ki asli road distance.
/// 3. Nahi mile to straight-line + 25%.
class RouteService {
  static const _osrm = 'https://router.project-osrm.org/route/v1/driving';
  static const _nominatim = 'https://nominatim.openstreetmap.org/search';
  static const _userAgent =
      'SafarTripPlanner/1.0 (Android; contact: safar@example.com)';

  static Future<ResolvedTrip> resolveTrip({
    required String from,
    required List<String> stops,
    required bool returnHome,
  }) async {
    final names = [from, ...stops];
    final cities = await Future.wait(names.map(_resolveCity));

    final legs = <ResolvedLeg>[];
    for (var i = 0; i < cities.length - 1; i++) {
      legs.add(await _leg(cities[i], cities[i + 1]));
    }
    if (returnHome && cities.length > 1) {
      legs.add(await _leg(cities.last, cities.first, isReturn: true));
    }

    return ResolvedTrip(
      origin: cities.first,
      stops: cities.sublist(1),
      legs: legs,
    );
  }

  static Future<CityInfo> _resolveCity(String name) async {
    return findCity(name) ?? await _geocode(name) ?? _fallback(name);
  }

  static Future<ResolvedLeg> _leg(
    CityInfo a,
    CityInfo b, {
    bool isReturn = false,
  }) async {
    final straight = haversineKm(a.lat, a.lon, b.lat, b.lon);
    final road = await _osrmDistance(a, b);
    return ResolvedLeg(
      fromCity: a,
      toCity: b,
      distanceKm: road ?? straight * 1.25,
      live: road != null,
      isReturn: isReturn,
    );
  }

  static CityInfo _fallback(String name) {
    return CityInfo(
      name.trim().isEmpty ? 'Unknown' : name.trim(),
      22.0,
      79.0,
      2,
      const [],
    );
  }

  static Future<double?> _osrmDistance(CityInfo a, CityInfo b) async {
    try {
      final url = Uri.parse(
        '$_osrm/${a.lon},${a.lat};${b.lon},${b.lat}?overview=false',
      );
      final res = await http
          .get(url, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return null;
      final meters = (routes.first as Map<String, dynamic>)['distance'] as num?;
      if (meters == null || meters <= 0) return null;
      return meters / 1000.0;
    } catch (_) {
      return null;
    }
  }

  static Future<CityInfo?> _geocode(String name) async {
    if (name.trim().isEmpty) return null;
    try {
      final url = Uri.parse(
        '$_nominatim?q=${Uri.encodeComponent('$name, India')}&format=json&limit=1',
      );
      final res = await http
          .get(url, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final list = jsonDecode(res.body) as List<dynamic>;
      if (list.isEmpty) return null;
      final first = list.first as Map<String, dynamic>;
      final lat = double.tryParse('${first['lat']}');
      final lon = double.tryParse('${first['lon']}');
      if (lat == null || lon == null) return null;
      final display = '${first['display_name']}'.split(',').first.trim();
      return CityInfo(
        display.isEmpty ? name.trim() : display,
        lat,
        lon,
        2,
        const [],
      );
    } catch (_) {
      return null;
    }
  }
}
