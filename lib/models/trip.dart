import 'dart:math' as math;

enum TravelStyle { economy, comfort, premium }

extension TravelStyleX on TravelStyle {
  String get label {
    switch (this) {
      case TravelStyle.economy:
        return 'Economy';
      case TravelStyle.comfort:
        return 'Comfort';
      case TravelStyle.premium:
        return 'Premium';
    }
  }

  String get hint {
    switch (this) {
      case TravelStyle.economy:
        return 'Sasta, basic stay';
      case TravelStyle.comfort:
        return 'Achha hotel, AC travel';
      case TravelStyle.premium:
        return 'Best hotels, flights';
    }
  }

  double get hotelMultiplier {
    switch (this) {
      case TravelStyle.economy:
        return 0.55;
      case TravelStyle.comfort:
        return 1.0;
      case TravelStyle.premium:
        return 2.1;
    }
  }
}

/// Ek destination + wahan kitne din.
class TripStop {
  final String city;
  final int days;

  const TripStop({required this.city, required this.days});

  Map<String, dynamic> toJson() => {'city': city, 'days': days};

  factory TripStop.fromJson(Map<String, dynamic> json) {
    return TripStop(
      city: json['city'] as String? ?? '',
      days: (json['days'] as num?)?.toInt() ?? 1,
    );
  }
}

class TripRequest {
  final String from;
  final List<TripStop> stops;
  final int travellers;
  final bool returnTrip;
  final TravelStyle style;
  final DateTime? startDate;

  const TripRequest({
    required this.from,
    required this.stops,
    required this.travellers,
    required this.returnTrip,
    required this.style,
    this.startDate,
  });

  int get days => stops.fold(0, (sum, s) => sum + s.days);
  List<String> get cities => stops.map((s) => s.city).toList();
  String get to => stops.isEmpty ? '' : stops.last.city;
  bool get multiCity => stops.length > 1;

  Map<String, dynamic> toJson() => {
    'from': from,
    'stops': stops.map((s) => s.toJson()).toList(),
    'travellers': travellers,
    'returnTrip': returnTrip,
    'style': style.name,
    'startDate': startDate?.toIso8601String(),
  };

  factory TripRequest.fromJson(Map<String, dynamic> json) {
    final style = TravelStyle.values.firstWhere(
      (s) => s.name == json['style'],
      orElse: () => TravelStyle.comfort,
    );
    final rawStops = json['stops'];
    final stops = <TripStop>[];
    if (rawStops is List) {
      for (final item in rawStops) {
        if (item is Map)
          stops.add(TripStop.fromJson(item.cast<String, dynamic>()));
      }
    }
    // Purane saved plans (v1) me sirf 'to' + 'days' the.
    if (stops.isEmpty) {
      final to = (json['to'] as String? ?? '').trim();
      final days = (json['days'] as num?)?.toInt() ?? 2;
      if (to.isNotEmpty) stops.add(TripStop(city: to, days: days));
    }
    return TripRequest(
      from: json['from'] as String? ?? '',
      stops: stops,
      travellers: (json['travellers'] as num?)?.toInt() ?? 2,
      returnTrip: json['returnTrip'] as bool? ?? true,
      style: style,
      startDate: DateTime.tryParse('${json['startDate'] ?? ''}'),
    );
  }
}

class BookingLink {
  final String label;
  final String url;

  const BookingLink(this.label, this.url);
}

class CostLine {
  final String label;
  final String note;
  final double amount;

  const CostLine(this.label, this.amount, {this.note = ''});
}

class TransportOption {
  final String mode;
  final String emoji;
  final double oneWayCost;
  final double hours;
  final List<String> steps;
  final String note;
  final List<BookingLink> links;
  final bool recommended;

  /// Is doori par ye transport sahi me chalega ya nahi.
  /// False ho to card par "Not available" dikhta hai aur select nahi hota.
  final bool available;
  final String unavailableReason;

  const TransportOption({
    required this.mode,
    required this.emoji,
    required this.oneWayCost,
    required this.hours,
    required this.steps,
    required this.note,
    this.links = const [],
    this.recommended = false,
    this.available = true,
    this.unavailableReason = '',
  });

  String get durationText => formatHours(hours);
}

/// Ek leg = ek chhoti journey (Delhi → Jaipur, phir Jaipur → Udaipur...).
class PlanLeg {
  final String fromCity;
  final String toCity;
  final double distanceKm;
  final List<TransportOption> options;
  final int recommendedIndex;
  final bool liveDistance;
  final bool isReturn;

  const PlanLeg({
    required this.fromCity,
    required this.toCity,
    required this.distanceKm,
    required this.options,
    required this.recommendedIndex,
    required this.liveDistance,
    this.isReturn = false,
  });

  TransportOption get best => options[recommendedIndex];

  String get title =>
      isReturn ? 'Wapas: $fromCity → $toCity' : '$fromCity → $toCity';
}

class HotelStay {
  final String city;
  final double perNight;
  final int nights;
  final String area;
  final String note;

  const HotelStay({
    required this.city,
    required this.perNight,
    required this.nights,
    required this.area,
    required this.note,
  });

  double get total => perNight * nights;
}

class DayPlan {
  final int day;
  final String city;
  final String title;
  final List<String> items;

  const DayPlan(this.day, this.city, this.title, this.items);
}

class TripPlan {
  final TripRequest request;
  final List<PlanLeg> legs;
  final List<HotelStay> hotels;
  final double distanceKm;
  final List<CostLine> costs;
  final double total;
  final List<DayPlan> itinerary;
  final List<String> tips;
  final String seasonNote;
  final bool liveDistance;

  const TripPlan({
    required this.request,
    required this.legs,
    required this.hotels,
    required this.distanceKm,
    required this.costs,
    required this.total,
    required this.itinerary,
    required this.tips,
    required this.seasonNote,
    required this.liveDistance,
  });

  double get perPerson {
    final people = request.travellers <= 0 ? 1 : request.travellers;
    return total / people;
  }

  int get hotelNights => hotels.fold(0, (sum, h) => sum + h.nights);

  double get hotelTotal => hotels.fold(0.0, (sum, h) => sum + h.total);

  String get fromCity => request.from;
  String get toCity => request.stops.isEmpty ? '' : request.stops.last.city;

  /// Maps link: pehla stop → aakhri stop (beech ke stops waypoints).
  String get routeLabel => [fromCity, ...request.cities].join(' → ');
}

String formatHours(double hours) {
  if (hours < 1) return '${(hours * 60).round()} min';
  final h = hours.floor();
  final m = ((hours - h) * 60).round();
  if (m == 0) return '$h ghante';
  return '$h ghante $m min';
}

/// Straight-line distance in km.
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}
