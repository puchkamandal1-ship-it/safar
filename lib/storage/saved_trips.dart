import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/cities.dart';
import '../logic/planner.dart';
import '../models/trip.dart';

class SavedLeg {
  final String fromName;
  final String toName;
  final double km;
  final bool live;
  final bool isReturn;

  const SavedLeg({
    required this.fromName,
    required this.toName,
    required this.km,
    required this.live,
    this.isReturn = false,
  });

  Map<String, dynamic> toJson() => {
    'from': fromName,
    'to': toName,
    'km': km,
    'live': live,
    'isReturn': isReturn,
  };

  factory SavedLeg.fromJson(Map<String, dynamic> json) {
    return SavedLeg(
      fromName: json['from'] as String? ?? '',
      toName: json['to'] as String? ?? '',
      km: (json['km'] as num?)?.toDouble() ?? 0,
      live: json['live'] as bool? ?? false,
      isReturn: json['isReturn'] as bool? ?? false,
    );
  }

  CityInfo get fromCity => findCity(fromName) ?? _fallback(fromName);
  CityInfo get toCity => findCity(toName) ?? _fallback(toName);

  static CityInfo _fallback(String name) => CityInfo(name, 22, 79, 2, const []);

  LegInput toInput() => LegInput(
    fromCity: fromCity,
    toCity: toCity,
    distanceKm: km,
    live: live,
    isReturn: isReturn,
  );
}

class SavedTrip {
  final TripRequest request;
  final List<SavedLeg> legs;
  final DateTime savedAt;

  const SavedTrip({
    required this.request,
    required this.legs,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
    'request': request.toJson(),
    'legs': legs.map((l) => l.toJson()).toList(),
    'savedAt': savedAt.toIso8601String(),
  };

  factory SavedTrip.fromJson(Map<String, dynamic> json) {
    final rawLegs = json['legs'];
    final legs = <SavedLeg>[];
    if (rawLegs is List) {
      for (final item in rawLegs) {
        if (item is Map) {
          legs.add(SavedLeg.fromJson(item.cast<String, dynamic>()));
        }
      }
    }
    return SavedTrip(
      request: TripRequest.fromJson(
        (json['request'] as Map?)?.cast<String, dynamic>() ?? {},
      ),
      legs: legs,
      savedAt: DateTime.tryParse('${json['savedAt']}') ?? DateTime.now(),
    );
  }

  bool get liveDistance => legs.any((l) => l.live);
  double get distanceKm => legs.fold(0.0, (sum, l) => sum + l.km);

  String get title => [request.from, ...request.cities].join(' → ');
  String get subtitle =>
      '${request.days} din • ${request.travellers} log • ${request.style.label}';
}

class TripStore {
  static const _key = 'saved_trips_v2';
  static const _oldKey = 'saved_trips_v1';

  static Future<List<SavedTrip>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? const [];
      final trips = <SavedTrip>[];
      for (final item in raw) {
        try {
          final map = jsonDecode(item) as Map<String, dynamic>;
          trips.add(SavedTrip.fromJson(map));
        } catch (_) {}
      }
      if (trips.isEmpty) {
        final old = prefs.getStringList(_oldKey) ?? const [];
        for (final item in old) {
          try {
            final map = jsonDecode(item) as Map<String, dynamic>;
            final request = TripRequest.fromJson(
              (map['request'] as Map?)?.cast<String, dynamic>() ?? {},
            );
            final km = (map['distanceKm'] as num?)?.toDouble() ?? 0;
            trips.add(
              SavedTrip(
                request: request,
                legs: [
                  SavedLeg(
                    fromName: request.from,
                    toName: request.to,
                    km: km,
                    live: map['liveDistance'] as bool? ?? false,
                  ),
                ],
                savedAt:
                    DateTime.tryParse('${map['savedAt']}') ?? DateTime.now(),
              ),
            );
          } catch (_) {}
        }
      }
      trips.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      return trips;
    } catch (_) {
      return const [];
    }
  }

  static Future<void> add(SavedTrip trip) async {
    final trips = await load();
    trips.insert(0, trip);
    final trimmed = trips.take(30).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      trimmed.map((t) => jsonEncode(t.toJson())).toList(),
    );
  }

  static Future<void> removeAt(int index) async {
    final trips = await load();
    if (index < 0 || index >= trips.length) return;
    trips.removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      trips.map((t) => jsonEncode(t.toJson())).toList(),
    );
  }
}
