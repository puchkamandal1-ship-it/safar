import '../lib/data/cities.dart';
import '../lib/data/curated.dart';
import '../lib/data/foods.dart';
import '../lib/data/photos.dart';
import '../lib/logic/planner.dart';
import '../lib/models/trip.dart';

int failures = 0;

void expect(bool ok, String label) {
  if (!ok) {
    failures++;
    print('FAIL: $label');
  } else {
    print('ok: $label');
  }
}

double roadKm(CityInfo a, CityInfo b) =>
    haversineKm(a.lat, a.lon, b.lat, b.lon) * 1.25;

TripPlan planFor({
  required String from,
  required List<(String, int)> stops,
  int people = 2,
  TravelStyle style = TravelStyle.comfort,
  bool returnTrip = true,
}) {
  final cities = <CityInfo>[
    findCity(from)!,
    for (final stop in stops) findCity(stop.$1)!,
  ];
  final legs = <LegInput>[
    for (var i = 0; i < cities.length - 1; i++)
      LegInput(
        fromCity: cities[i],
        toCity: cities[i + 1],
        distanceKm: roadKm(cities[i], cities[i + 1]),
        live: true,
      ),
  ];
  if (returnTrip && cities.length > 1) {
    legs.add(
      LegInput(
        fromCity: cities.last,
        toCity: cities.first,
        distanceKm: roadKm(cities.last, cities.first),
        live: true,
        isReturn: true,
      ),
    );
  }
  return Planner.build(
    request: TripRequest(
      from: cities.first.name,
      stops: [
        for (var i = 0; i < stops.length; i++)
          TripStop(city: cities[i + 1].name, days: stops[i].$2),
      ],
      travellers: people,
      returnTrip: returnTrip,
      style: style,
    ),
    legs: legs,
    stops: [
      for (var i = 0; i < stops.length; i++)
        StopInput(cities[i + 1], stops[i].$2),
    ],
  );
}

void main() {
  // ------------------------------------------------ trip date save/load
  final dated = TripRequest(
    from: 'Delhi',
    stops: [const TripStop(city: 'Raipur', days: 3)],
    travellers: 2,
    returnTrip: true,
    style: TravelStyle.comfort,
    startDate: DateTime(2026, 12, 20),
  );
  final restored = TripRequest.fromJson(dated.toJson());
  expect(restored.startDate != null, 'startDate save hota hai');
  expect(
    restored.startDate!.year == 2026 &&
        restored.startDate!.month == 12 &&
        restored.startDate!.day == 20,
    'startDate wapas milta hai',
  );
  expect(findCity('Raipur') != null, 'Raipur city DB me hai');
  expect(foodsForCity('Raipur').isNotEmpty, 'Raipur ka famous khana hai');
  expect(foodsForCity('Delhi').length >= 4, 'Delhi ka famous khana hai');
  expect(
    kCityPhotos['raipur']?.endsWith('raipur.jpg') ?? false,
    'Raipur photo hai',
  );
  expect(
    spotPhoto('Raipur', 'Chitrakote Falls') != null,
    'Chitrakote photo hai',
  );
  expect(
    spotPhoto('Jaipur', 'City Palace') == null,
    'Jaipur City Palace me Udaipur wali photo nahi',
  );
  expect(
    foodsForCity('KoiAjeebSheharXYZ').isEmpty,
    'bina list wala shehar khali',
  );
  final undated = TripRequest.fromJson(const <String, dynamic>{
    'from': 'Delhi',
  });
  expect(undated.startDate == null, 'purana save bina date ke bhi chalta hai');

  // ------------------------------------------------ single city, 3 din
  final jaipur = planFor(from: 'Delhi', stops: [('Jaipur', 3)]);
  expect(jaipur.itinerary.length == 3, 'jaipur 3 din = 3 day plans');
  expect(jaipur.itinerary.last.title.contains('wapas'), 'last day wapas');
  expect(
    jaipur.itinerary.first.items.any((i) => i.contains('Jaipur')),
    'day1 me destination',
  );
  expect(jaipur.hotelNights == 2, '3 din = 2 hotel nights');
  expect(
    jaipur.costs.any((c) => c.label.startsWith('Hotel')),
    'hotel cost line',
  );
  expect(jaipur.total > 0, 'total > 0');
  expect(
    (jaipur.total - jaipur.costs.fold<double>(0, (s, c) => s + c.amount))
            .abs() <
        0.01,
    'total = sum',
  );
  expect(jaipur.legs.length == 2, 'aana-jaana = 2 leg');
  expect(jaipur.legs.last.isReturn, 'return leg flagged');

  // ------------------------------------------------ 1 din ka trip
  final dayTrip = planFor(from: 'Pune', stops: [('Mumbai', 1)], people: 3);
  expect(dayTrip.hotelNights == 0, '1 din = 0 hotel nights');
  expect(
    !dayTrip.costs.any((c) => c.label.startsWith('Hotel')),
    '1 din me hotel cost nahi',
  );
  expect(dayTrip.itinerary.length == 1, '1 din = 1 day plan');
  expect(
    dayTrip.itinerary.first.title.toLowerCase().contains('wapas'),
    '1 din ka plan wapas aata hai',
  );

  // ------------------------------------------------ long distance
  final leh = planFor(
    from: 'Delhi',
    stops: [('Leh', 5)],
    style: TravelStyle.premium,
  );
  expect(leh.legs.first.best.emoji == '✈️', 'Delhi-Leh me flight best');
  expect(leh.itinerary.length == 5, 'leh 5 din = 5 plans');

  // ------------------------------------------------ multi-city
  final multi = planFor(from: 'Delhi', stops: [('Jaipur', 2), ('Udaipur', 2)]);
  expect(multi.legs.length == 3, '2 stop + wapas = 3 leg');
  expect(multi.hotels.length == 2, 'har city ka hotel');
  expect(multi.hotelNights == 3, 'multi-city hotel nights');
  expect(multi.itinerary.length == 4, 'multi-city total din');
  expect(multi.routeLabel == 'Delhi → Jaipur → Udaipur', 'route label sahi');
  expect(
    multi.costs.first.label.contains('3 leg'),
    'transport line me leg count',
  );

  // ------------------------------------------------ style / return
  final oneWay = planFor(
    from: 'Delhi',
    stops: [('Jaipur', 3)],
    returnTrip: false,
  );
  expect(
    oneWay.costs.first.amount < jaipur.costs.first.amount,
    'one way transport sasta',
  );
  expect(oneWay.hotelNights == 3, 'one way me 3 raat hotel');
  expect(jaipur.hotelNights == 2, 'aana-jaana me 2 raat hotel');

  final premium = planFor(
    from: 'Delhi',
    stops: [('Jaipur', 3)],
    style: TravelStyle.premium,
  );
  expect(premium.total > jaipur.total, 'premium mehnga');

  final solo = planFor(
    from: 'Mumbai',
    stops: [('Pune', 2)],
    people: 1,
    style: TravelStyle.economy,
  );
  expect(solo.hotels.first.note.contains('1 room'), 'solo 1 room');

  // ------------------------------------------------ booking links
  expect(
    jaipur.legs.every(
      (leg) => leg.options
          .where((o) => o.available)
          .every((o) => o.links.isNotEmpty),
    ),
    'har available transport option me booking link',
  );

  // ------------------------------------------------ transport availability
  TransportOption byEmoji(TripPlan plan, String emoji) =>
      plan.legs.first.options.firstWhere((o) => o.emoji == emoji);
  expect(jaipur.legs.first.options.length == 5, '5 transport options hamesha');
  expect(byEmoji(jaipur, '🏍️').available, 'Delhi-Jaipur bike available');
  expect(byEmoji(jaipur, '🚗').available, 'Delhi-Jaipur car available');
  expect(byEmoji(jaipur, '🚌').available, 'Delhi-Jaipur bus available');
  expect(byEmoji(jaipur, '🚆').available, 'Delhi-Jaipur train available');
  expect(!byEmoji(jaipur, '✈️').available, 'chhoti doori flight not available');
  expect(
    byEmoji(jaipur, '✈️').unavailableReason.isNotEmpty,
    'flight not available ki wajah hai',
  );
  final raipurPlan = planFor(from: 'Delhi', stops: [('Raipur', 3)]);
  expect(
    !byEmoji(raipurPlan, '🏍️').available,
    'Delhi-Raipur bike not available',
  );
  expect(
    !byEmoji(raipurPlan, '🚗').available,
    'Delhi-Raipur car not available',
  );
  expect(byEmoji(raipurPlan, '🚆').available, 'Delhi-Raipur train available');
  expect(byEmoji(raipurPlan, '✈️').available, 'Delhi-Raipur flight available');
  expect(
    raipurPlan.legs.every((l) => l.best.available),
    'best hamesha available hota hai',
  );
  expect(
    jaipur.legs.every((l) => l.best.available),
    'Jaipur best bhi available hai',
  );

  // ------------------------------------------------ curated tarzan-style data
  expect(kDestinations.length >= 16, '16+ curated destinations');
  expect(kTrips.length >= 10, '10+ ready-made trips');
  expect(
    kDestinations.map((d) => d.city).toSet().length == kDestinations.length,
    'destination cities unique',
  );
  expect(
    kTrips.map((t) => t.id).toSet().length == kTrips.length,
    'trip ids unique',
  );
  expect(kDestinationFilters.first == 'All', 'dest filters start with All');
  expect(kTripFilters.first == 'All', 'trip filters start with All');

  final udaipur = kDestinations.firstWhere((d) => d.city == 'Udaipur');
  final udaipurPrice = destinationPrice(udaipur, 'Delhi');
  expect(udaipurPrice != null && udaipurPrice > 2000, 'Udaipur price estimate');
  expect(destinationPrice(udaipur, 'Udaipur') == null, 'same city no price');

  for (final dest in kDestinations) {
    expect(findCity(dest.city) != null, 'city DB me ${dest.city}');
    expect(dest.days >= 2, '${dest.city} me 2+ din');
  }
  for (final trip in kTrips) {
    expect(tripPrice(trip, 'Delhi') > 2000, '${trip.title} me price');
    expect(trip.days > 0, '${trip.title} me din');
    for (final stop in trip.stops) {
      expect(
        findCity(stop.city) != null,
        '${trip.title} stop ${stop.city} DB me',
      );
    }
  }
  final lake = kTrips.firstWhere((t) => t.id == 'lake-affair');
  expect(lake.days == 4, 'lake affair 4 din');
  expect(lake.nightsLabel.contains('3N Udaipur'), 'lake affair nights');

  print('');
  print(failures == 0 ? 'SAB TEST PASS ✅' : '$failures TEST FAIL ❌');
}
