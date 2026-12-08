import 'dart:math' as math;

import '../logic/planner.dart';
import '../models/trip.dart';
import 'cities.dart';

/// Scene art ka type — Flutter me custom painter isse drawing chunta hai.
enum SceneKind { mountain, beach, heritage, backwater, desert, city }

class CuratedDestination {
  final String city;
  final String category;
  final String tagline;
  final String emoji;
  final SceneKind scene;
  final int days;

  const CuratedDestination({
    required this.city,
    required this.category,
    required this.tagline,
    required this.emoji,
    required this.scene,
    required this.days,
  });
}

class CuratedTrip {
  final String id;
  final String title;
  final String blurb;
  final List<String> tags;
  final List<TripStop> stops;
  final TravelStyle style;
  final int people;
  final SceneKind scene;
  final String emoji;
  final String routeLabel;
  final List<String> inclusions;

  const CuratedTrip({
    required this.id,
    required this.title,
    required this.blurb,
    required this.tags,
    required this.stops,
    required this.style,
    required this.people,
    required this.scene,
    required this.emoji,
    required this.routeLabel,
    required this.inclusions,
  });

  int get days => stops.fold(0, (sum, s) => sum + s.days);

  /// "3N Udaipur · 2N Jaipur" jaisa chhota text.
  String get nightsLabel {
    final parts = <String>[];
    for (var i = 0; i < stops.length; i++) {
      final isLast = i == stops.length - 1;
      final nights = isLast ? math.max(stops[i].days - 1, 0) : stops[i].days;
      parts.add(nights > 0 ? '${nights}N ${stops[i].city}' : stops[i].city);
    }
    return parts.join(' · ');
  }
}

const List<CuratedDestination> kDestinations = [
  CuratedDestination(
    city: 'Udaipur',
    category: 'Heritage',
    tagline: 'Jheelon ka shehar, raaton me sunehra.',
    emoji: '🕌',
    scene: SceneKind.heritage,
    days: 3,
  ),
  CuratedDestination(
    city: 'Goa',
    category: 'Beach',
    tagline: 'Beach, shacks aur susegad life.',
    emoji: '🌴',
    scene: SceneKind.beach,
    days: 4,
  ),
  CuratedDestination(
    city: 'Manali',
    category: 'Adventure',
    tagline: 'Pahad, snow aur Solang ki ghoom.',
    emoji: '🏔️',
    scene: SceneKind.mountain,
    days: 4,
  ),
  CuratedDestination(
    city: 'Jaipur',
    category: 'Heritage',
    tagline: 'Rajwadi haveliyan, bazaar aur gulabi sheher.',
    emoji: '🏰',
    scene: SceneKind.heritage,
    days: 3,
  ),
  CuratedDestination(
    city: 'Leh',
    category: 'Adventure',
    tagline: 'Duniya ke sabse oonche raste aur blue lakes.',
    emoji: '🛣️',
    scene: SceneKind.mountain,
    days: 6,
  ),
  CuratedDestination(
    city: 'Munnar',
    category: 'Nature',
    tagline: 'Chai ke baag, badal aur hariyaali.',
    emoji: '🍃',
    scene: SceneKind.backwater,
    days: 3,
  ),
  CuratedDestination(
    city: 'Varanasi',
    category: 'Heritage',
    tagline: 'Ganga aarti, ghats aur purani rooh.',
    emoji: '🪔',
    scene: SceneKind.heritage,
    days: 2,
  ),
  CuratedDestination(
    city: 'Rishikesh',
    category: 'Adventure',
    tagline: 'Rafting, cafes aur Ganga ke kinare.',
    emoji: '🛶',
    scene: SceneKind.mountain,
    days: 3,
  ),
  CuratedDestination(
    city: 'Port Blair',
    category: 'Beach',
    tagline: 'Neela paani, safed ret aur coral.',
    emoji: '🐠',
    scene: SceneKind.beach,
    days: 5,
  ),
  CuratedDestination(
    city: 'Darjeeling',
    category: 'Nature',
    tagline: 'Toy train, chai aur Kanchenjunga.',
    emoji: '🚂',
    scene: SceneKind.mountain,
    days: 3,
  ),
  CuratedDestination(
    city: 'Alappuzha',
    category: 'Nature',
    tagline: 'Houseboat aur backwaters ki shaant.',
    emoji: '🛥️',
    scene: SceneKind.backwater,
    days: 2,
  ),
  CuratedDestination(
    city: 'Jaisalmer',
    category: 'Heritage',
    tagline: 'Registan, qile aur desert camp.',
    emoji: '🐪',
    scene: SceneKind.desert,
    days: 3,
  ),
  CuratedDestination(
    city: 'Kochi',
    category: 'Heritage',
    tagline: 'Portuguese vibes, cafes aur fishing nets.',
    emoji: '⚓',
    scene: SceneKind.beach,
    days: 3,
  ),
  CuratedDestination(
    city: 'Shimla',
    category: 'Nature',
    tagline: 'Mall Road, pine trees aur thandi hawa.',
    emoji: '🌲',
    scene: SceneKind.mountain,
    days: 3,
  ),
  CuratedDestination(
    city: 'Pondicherry',
    category: 'Beach',
    tagline: 'French quarter, cafes aur clean beaches.',
    emoji: '🏖️',
    scene: SceneKind.beach,
    days: 3,
  ),
  CuratedDestination(
    city: 'Hampi',
    category: 'Heritage',
    tagline: 'Patthar ke mandir aur surreal landscape.',
    emoji: '🪨',
    scene: SceneKind.desert,
    days: 3,
  ),
  CuratedDestination(
    city: 'Raipur',
    category: 'Nature',
    tagline: 'Chhattisgarh ki rajdhani, jharne aur hariyaali.',
    emoji: '🏞️',
    scene: SceneKind.backwater,
    days: 3,
  ),
];

const List<CuratedTrip> kTrips = [
  CuratedTrip(
    id: 'lake-affair',
    title: 'A Lake Affair',
    blurb: 'Palace stay, lake-side dinner aur private transfers.',
    tags: ['Honeymoon', 'Premium'],
    stops: [TripStop(city: 'Udaipur', days: 4)],
    style: TravelStyle.premium,
    people: 2,
    scene: SceneKind.heritage,
    emoji: '🕌',
    routeLabel: 'Udaipur',
    inclusions: ['Hotel', 'Transfers', 'Sightseeing'],
  ),
  CuratedTrip(
    id: 'royal-rajasthan',
    title: 'Royal Rajasthan',
    blurb: 'Haveliyan, qile aur Marwar ka swaad.',
    tags: ['Heritage', 'Family'],
    stops: [
      TripStop(city: 'Jaipur', days: 2),
      TripStop(city: 'Jodhpur', days: 2),
      TripStop(city: 'Udaipur', days: 3),
    ],
    style: TravelStyle.comfort,
    people: 4,
    scene: SceneKind.desert,
    emoji: '🏰',
    routeLabel: 'Rajasthan',
    inclusions: ['Hotel', 'Cab', 'Guide'],
  ),
  CuratedTrip(
    id: 'leh-adrenaline',
    title: 'Leh ka adrenaline',
    blurb: 'Pangong, Nubra aur duniya ka sabse ooncha rasta.',
    tags: ['Adventure'],
    stops: [TripStop(city: 'Leh', days: 6)],
    style: TravelStyle.comfort,
    people: 2,
    scene: SceneKind.mountain,
    emoji: '🏔️',
    routeLabel: 'Leh',
    inclusions: ['Hotel', 'Bike', 'Permits'],
  ),
  CuratedTrip(
    id: 'goa-escape',
    title: 'Goa quick escape',
    blurb: 'Weekend me beach, shack aur sunset.',
    tags: ['Quick escape', 'Beach'],
    stops: [TripStop(city: 'Goa', days: 3)],
    style: TravelStyle.economy,
    people: 4,
    scene: SceneKind.beach,
    emoji: '🌴',
    routeLabel: 'Goa',
    inclusions: ['Hotel', 'Scooter', 'Beach hop'],
  ),
  CuratedTrip(
    id: 'kerala-family',
    title: 'Kerala family cruise',
    blurb: 'Backwaters, tea gardens aur houseboat.',
    tags: ['Family', 'Nature'],
    stops: [
      TripStop(city: 'Kochi', days: 2),
      TripStop(city: 'Munnar', days: 2),
      TripStop(city: 'Alappuzha', days: 2),
    ],
    style: TravelStyle.comfort,
    people: 5,
    scene: SceneKind.backwater,
    emoji: '🍃',
    routeLabel: 'Kerala',
    inclusions: ['Hotel', 'Houseboat', 'Cab'],
  ),
  CuratedTrip(
    id: 'himachal-honeymoon',
    title: 'Himachal honeymoon',
    blurb: 'Pine forests, snow aur cozy cafes.',
    tags: ['Honeymoon', 'Premium'],
    stops: [
      TripStop(city: 'Shimla', days: 2),
      TripStop(city: 'Manali', days: 3),
    ],
    style: TravelStyle.premium,
    people: 2,
    scene: SceneKind.mountain,
    emoji: '🌲',
    routeLabel: 'Himachal',
    inclusions: ['Hotel', 'Cab', 'Sightseeing'],
  ),
  CuratedTrip(
    id: 'rishikesh-weekend',
    title: 'Rishikesh weekend',
    blurb: 'Rafting, Triveni ghat aur cafe hopping.',
    tags: ['Quick escape', 'Adventure'],
    stops: [TripStop(city: 'Rishikesh', days: 2)],
    style: TravelStyle.economy,
    people: 4,
    scene: SceneKind.mountain,
    emoji: '🛶',
    routeLabel: 'Rishikesh',
    inclusions: ['Stay', 'Rafting', 'Cafe'],
  ),
  CuratedTrip(
    id: 'varanasi-spiritual',
    title: 'Varanasi spiritual',
    blurb: 'Ganga aarti, boat ride aur purani galiyan.',
    tags: ['Heritage'],
    stops: [TripStop(city: 'Varanasi', days: 3)],
    style: TravelStyle.comfort,
    people: 2,
    scene: SceneKind.heritage,
    emoji: '🪔',
    routeLabel: 'Varanasi',
    inclusions: ['Hotel', 'Boat', 'Guide'],
  ),
  CuratedTrip(
    id: 'andaman-premium',
    title: 'Andaman premium',
    blurb: 'Cellular jail, coral reefs aur Radhanagar.',
    tags: ['Premium', 'Beach'],
    stops: [TripStop(city: 'Port Blair', days: 5)],
    style: TravelStyle.premium,
    people: 2,
    scene: SceneKind.beach,
    emoji: '🐠',
    routeLabel: 'Andaman',
    inclusions: ['Hotel', 'Ferry', 'Snorkel'],
  ),
  CuratedTrip(
    id: 'hampi-slow',
    title: 'Hampi slow travel',
    blurb: 'Cycle, ruins aur Matanga Hill ka sunset.',
    tags: ['Heritage', 'Adventure'],
    stops: [TripStop(city: 'Hampi', days: 3)],
    style: TravelStyle.economy,
    people: 2,
    scene: SceneKind.desert,
    emoji: '🪨',
    routeLabel: 'Hampi',
    inclusions: ['Stay', 'Cycle', 'Guide'],
  ),
];

const List<String> kDestinationFilters = [
  'All',
  'Adventure',
  'Nature',
  'Heritage',
  'Beach',
];

const List<String> kTripFilters = [
  'All',
  'Honeymoon',
  'Family',
  'Adventure',
  'Quick escape',
  'Heritage',
  'Beach',
  'Nature',
  'Premium',
];

CityInfo _cityOrFallback(String name) {
  final found = findCity(name);
  if (found != null) return found;
  return CityInfo(
    name.trim().isEmpty ? 'Unknown' : name.trim(),
    22,
    79,
    2,
    const [],
  );
}

double _roadKm(CityInfo a, CityInfo b) =>
    haversineKm(a.lat, a.lon, b.lat, b.lon) * 1.25;

/// Same estimate engine jo result screen use karta hai.
double estimatePerPerson({
  required String from,
  required List<TripStop> stops,
  required int people,
  required TravelStyle style,
  bool returnTrip = true,
}) {
  if (stops.isEmpty) return 0;
  final everyone = math.max(people, 1);
  final origin = _cityOrFallback(from);
  final cities = <CityInfo>[
    origin,
    for (final stop in stops) _cityOrFallback(stop.city),
  ];
  if (cities.length < 2) return 0;

  final legs = <LegInput>[
    for (var i = 0; i < cities.length - 1; i++)
      LegInput(
        fromCity: cities[i],
        toCity: cities[i + 1],
        distanceKm: math.max(_roadKm(cities[i], cities[i + 1]), 1),
        live: false,
      ),
  ];
  if (returnTrip) {
    legs.add(
      LegInput(
        fromCity: cities.last,
        toCity: cities.first,
        distanceKm: math.max(_roadKm(cities.last, cities.first), 1),
        live: false,
        isReturn: true,
      ),
    );
  }

  final plan = Planner.build(
    request: TripRequest(
      from: origin.name,
      stops: stops,
      travellers: everyone,
      returnTrip: returnTrip,
      style: style,
    ),
    legs: legs,
    stops: [
      for (var i = 0; i < stops.length; i++)
        StopInput(cities[i + 1], stops[i].days),
    ],
  );
  return plan.total / everyone;
}

/// Card par dikhne wala per-person price. Same city ho to null.
double? destinationPrice(CuratedDestination dest, String from) {
  if (from.trim().toLowerCase() == dest.city.toLowerCase()) return null;
  final price = estimatePerPerson(
    from: from,
    stops: [TripStop(city: dest.city, days: dest.days)],
    people: 2,
    style: TravelStyle.comfort,
  );
  return price <= 0 ? null : price;
}

double tripPrice(CuratedTrip trip, String from) {
  return estimatePerPerson(
    from: from,
    stops: trip.stops,
    people: trip.people,
    style: trip.style,
  );
}
