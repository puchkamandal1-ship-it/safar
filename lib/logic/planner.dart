import 'dart:math' as math;

import '../data/cities.dart';
import '../models/trip.dart';

/// Planner ko sirf ye chahiye — route service se aane wala data.
class LegInput {
  final CityInfo fromCity;
  final CityInfo toCity;
  final double distanceKm;
  final bool live;
  final bool isReturn;

  const LegInput({
    required this.fromCity,
    required this.toCity,
    required this.distanceKm,
    required this.live,
    this.isReturn = false,
  });
}

class StopInput {
  final CityInfo city;
  final int days;

  const StopInput(this.city, this.days);
}

/// Estimate engine.
///
/// Sab rates India ke average 2025-26 market rates par based hain.
/// Ye "estimate" hai, live ticket price nahi — live price ke liye
/// IRCTC / redBus / MakeMyTrip type API chahiye hoti hai jo paid hoti hai.
class Planner {
  // ---- per km rates (INR, one way, per person unless noted) ----
  static const double busPerKm = 1.9;
  static const double trainSleeperPerKm = 0.55;
  static const double trainAcPerKm = 1.35;
  static const double cabPerKm = 13.0;
  static const double cabBase = 250;
  static const double flightBase = 2600;
  static const double flightPerKm = 3.4;
  static const double bikePerKm = 3.0;

  // Har transport kitni doori tak sahi rehta hai (km).
  // Isse zyada par option "Not available" dikhta hai.
  static const double bikeMaxKm = 400;
  static const double carMaxKm = 1000;
  static const double busMaxKm = 1500;
  static const double trainMaxKm = 3000;
  static const double trainMinKm = 80;
  static const double flightMinKm = 300;

  /// Hotel base per room per night by city tier.
  static const Map<int, double> hotelBase = {1: 3800, 2: 2400, 3: 1500};

  static double foodPerDay(TravelStyle s) {
    switch (s) {
      case TravelStyle.economy:
        return 400;
      case TravelStyle.comfort:
        return 750;
      case TravelStyle.premium:
        return 1600;
    }
  }

  static double localPerDay(TravelStyle s) {
    switch (s) {
      case TravelStyle.economy:
        return 250;
      case TravelStyle.comfort:
        return 550;
      case TravelStyle.premium:
        return 1400;
    }
  }

  static double activitiesPerDay(TravelStyle s) {
    switch (s) {
      case TravelStyle.economy:
        return 250;
      case TravelStyle.comfort:
        return 600;
      case TravelStyle.premium:
        return 1300;
    }
  }

  static TripPlan build({
    required TripRequest request,
    required List<LegInput> legs,
    required List<StopInput> stops,
  }) {
    final people = math.max(request.travellers, 1);
    final style = request.style;
    final days = request.days <= 0 ? 1 : request.days;
    final rooms = (people / 2).ceil();

    // ---------------- transport legs ----------------
    final planLegs = <PlanLeg>[];
    for (final leg in legs) {
      final dist = math.max(leg.distanceKm, 1.0);
      final options = _options(
        dist: dist,
        fromName: leg.fromCity.name,
        toName: leg.toCity.name,
        people: people,
        style: style,
      );
      final best = _bestIndex(options, dist, people, style);
      planLegs.add(
        PlanLeg(
          fromCity: leg.fromCity.name,
          toCity: leg.toCity.name,
          distanceKm: dist,
          options: options,
          recommendedIndex: best,
          liveDistance: leg.live,
          isReturn: leg.isReturn,
        ),
      );
    }
    if (planLegs.isEmpty) {
      final fallback = StopInput(_fallbackCity(request.to), days);
      final list = _options(
        dist: 100,
        fromName: request.from,
        toName: fallback.city.name,
        people: people,
        style: style,
      );
      planLegs.add(
        PlanLeg(
          fromCity: request.from,
          toCity: fallback.city.name,
          distanceKm: 100,
          options: list,
          recommendedIndex: _bestIndex(list, 100, people, style),
          liveDistance: false,
        ),
      );
    }

    final transport = planLegs.fold<double>(
      0,
      (sum, leg) => sum + leg.best.oneWayCost,
    );

    // ---------------- hotels ----------------
    final hotels = <HotelStay>[];
    var stopIndex = 0;
    for (final stop in stops) {
      final isLast = stopIndex == stops.length - 1;
      final nights = (isLast && request.returnTrip)
          ? math.max(stop.days - 1, 0)
          : math.max(stop.days, 0);
      final tier = stop.city.tier;
      final baseNight = hotelBase[tier] ?? 2400;
      hotels.add(
        HotelStay(
          city: stop.city.name,
          perNight: baseNight * style.hotelMultiplier * rooms,
          nights: nights,
          area: _hotelArea(stop.city),
          note:
              '${_tierName(tier)} city • $rooms room • ${style.label} category',
        ),
      );
      stopIndex++;
    }

    final hotelTotal = hotels.fold<double>(0, (sum, h) => sum + h.total);

    // ---------------- costs ----------------
    final food = foodPerDay(style) * people * days;
    final local = localPerDay(style) * days;
    final activities = activitiesPerDay(style) * people * days;
    final buffer = (transport + hotelTotal + food + local + activities) * 0.08;

    final costs = <CostLine>[
      CostLine(
        request.returnTrip
            ? 'Transport (aana-jaana, ${planLegs.length} leg)'
            : 'Transport (one way, ${planLegs.length} leg)',
        transport,
        note: '$people log',
      ),
      if (hotelTotal > 0)
        CostLine(
          'Hotel — ${hotels.fold(0, (s, h) => s + h.nights)} raat',
          hotelTotal,
          note: '${hotels.length} jagah',
        ),
      CostLine('Khana-peena', food, note: '$days din, $people log'),
      CostLine('Local auto/cab', local, note: '$days din'),
      CostLine('Ghumna / entry tickets', activities, note: '$people log'),
      CostLine('Buffer (8%)', buffer, note: 'chhoti badi cheezein'),
    ];
    final total = costs.fold<double>(0, (sum, c) => sum + c.amount);

    // ---------------- itinerary ----------------
    final itinerary = _itinerary(
      request: request,
      stops: stops,
      legs: planLegs,
      fallbackSpots: stops.isEmpty,
    );

    // ---------------- tips ----------------
    final tips = <String>[
      'Rates estimate hain — booking se pehle actual price check karein.',
      if (stops.length > 1)
        '${stops.length} shehar wala trip hai — har city ka hotel alag book karega, check-in/out ka time dekh lein.',
      if (days >= 4) 'Zada din hain to ek hi jagah 2+ raat rukein, roz checkout karne se time waste hota hai.',
      if (planLegs.any((l) => l.distanceKm > 700)) 'Long route hai — travel me pura din lag sakta hai, isliye us din kuch aur plan na karein.',
      if (style == TravelStyle.economy)
        'Homestay / dorm se hotel ka kharcha aadha ho sakta hai.',
      'Weekend par hotel 20-30% mehnga hota hai, weekday par plan karein.',
      'Sab tickets aur hotel ki copy phone me offline rakhein.',
    ];

    final seasonNote = _seasonNote(
      DateTime.now().month,
      stops.isEmpty ? request.to : stops.last.city.name,
    );

    return TripPlan(
      request: request,
      legs: planLegs,
      hotels: hotels,
      distanceKm: planLegs.fold<double>(0, (sum, l) => sum + l.distanceKm),
      costs: costs,
      total: total,
      itinerary: itinerary,
      tips: tips,
      seasonNote: seasonNote,
      liveDistance: planLegs.any((l) => l.liveDistance),
    );
  }

  static CityInfo _fallbackCity(String name) {
    return CityInfo(
      name.trim().isEmpty ? 'Unknown' : name.trim(),
      22,
      79,
      2,
      const [],
    );
  }

  // ---------------------------------------------------------------- options
  // Saare 5 transport hamesha list me aate hain. Jo is doori par nahi chal
  // sakta, wo "Not available" bankar aata hai taaki user ko saaf dikhe.
  static List<TransportOption> _options({
    required double dist,
    required String fromName,
    required String toName,
    required int people,
    required TravelStyle style,
  }) {
    final d = dist.round();
    final options = <TransportOption>[];

    // ---- Bike ----
    final bikeOk = dist <= bikeMaxKm;
    final bikes = (people / 2).ceil();
    options.add(
      TransportOption(
        mode: 'Bike (Motorbike ride)',
        emoji: '🏍️',
        oneWayCost: bikeOk ? math.max(dist * bikePerKm * bikes, 120.0) : 0,
        hours: dist / 45.0,
        note:
            'Petrol ka kharcha hai. Ek bike par 2 log aaram se baithte hain, '
            'isliye $bikes bike lagi. Bike rent par leni ho to kharcha alag hoga.',
        steps: [
          '$fromName se $toName tak apni bike se ride — helmet aur saare documents saath rakhein.',
          'Har 80-100 km par chhoti break lein, thakaan me ride na karein.',
          'Pehle din subah jaldi niklein taaki shaam tak pahunch jayein.',
        ],
        links: bikeOk ? _links('bike', fromName, toName) : const [],
        available: bikeOk,
        unavailableReason:
            'Ye route $d km hai — bike par ek din me safe aur comfortable nahi hoga. '
            '${bikeMaxKm.round()} km tak ke liye bike sahi rehti hai.',
      ),
    );

    // ---- Car / Cab ----
    final carOk = dist <= carMaxKm;
    final totalCab = cabBase + dist * cabPerKm;
    options.add(
      TransportOption(
        mode: people > 4 ? 'Car (2 cars / SUV)' : 'Car / Cab',
        emoji: '🚗',
        oneWayCost: carOk ? totalCab * (people > 4 ? 1.7 : 1.0) : 0,
        hours: dist / 52.0,
        note:
            'Toll + parking alag (approx ₹${(dist * 1.1).round()}). 4-6 logo ke liye sasta padta hai.',
        steps: [
          'Ola / Uber / local taxi $fromName → $toName.',
          'Outstation cab 1 din pehle book karein, driver ka number le lein.',
          'Toll, parking aur driver bhatta alag se lagta hai.',
        ],
        links: carOk ? _links('cab', fromName, toName) : const [],
        available: carOk,
        unavailableReason:
            'Ye route $d km hai — ${carMaxKm.round()} km se upar cab ek din me '
            'bahut thakaan bhara hota hai. Train ya flight sahi rahega.',
      ),
    );

    // ---- Bus ----
    final busOk = dist <= busMaxKm;
    final busPerPerson = math.max(dist * busPerKm, 120.0);
    options.add(
      TransportOption(
        mode: 'Bus (AC / Sleeper)',
        emoji: '🚌',
        oneWayCost: busOk ? busPerPerson * people : 0,
        hours: dist / 42.0,
        note: 'State/private AC sleeper. Raat ki bus me ek hotel night bach jati hai.',
        steps: [
          '$fromName bus stand / private operator se $toName ke liye AC sleeper bus.',
          'Online booking: redBus / AbhiBus ya app se 3-4 din pehle.',
          '$toName pahunch kar auto se hotel (₹150-300).',
        ],
        links: busOk ? _links('bus', fromName, toName) : const [],
        available: busOk,
        unavailableReason:
            'Ye route $d km hai — ${busMaxKm.round()} km se lambi bus journey '
            'aam taur par nahi milti. Train ya flight dekhein.',
      ),
    );

    // ---- Train ----
    final trainOk = dist >= trainMinKm && dist <= trainMaxKm;
    final trainAc = style != TravelStyle.economy;
    final trainPerPerson =
        math.max(dist * (trainAc ? trainAcPerKm : trainSleeperPerKm), 90.0) +
        (trainAc ? 75 : 35);
    options.add(
      TransportOption(
        mode: trainAc ? 'Train (3AC / 2AC)' : 'Train (Sleeper)',
        emoji: '🚆',
        oneWayCost: trainOk ? trainPerPerson * people : 0,
        hours: dist / 55.0,
        note: 'IRCTC par seat availability check karein, Tatkal ka option bhi hai.',
        steps: [
          'IRCTC / railway station se $fromName → $toName train.',
          '${trainAc ? '3AC/2AC' : 'Sleeper'} class book karein, return bhi saath soch lein.',
          'Station se hotel tak auto/cab (₹150-350).',
        ],
        links: trainOk ? _links('train', fromName, toName) : const [],
        available: trainOk,
        unavailableReason: dist < trainMinKm
            ? 'Sirf $d km ki doori hai — iske liye train nahi milti. '
                  'Bike, car ya bus sahi rahega.'
            : 'Ye route $d km hai — ${trainMaxKm.round()} km se upar train '
                  'bahut lamba padega. Flight sahi rahega.',
      ),
    );

    // ---- Flight ----
    final flightOk = dist >= flightMinKm;
    final flightPerPerson = flightBase + dist * flightPerKm;
    options.add(
      TransportOption(
        mode: 'Flight',
        emoji: '✈️',
        oneWayCost: flightOk ? flightPerPerson * people : 0,
        hours: 1.2 + dist / 700.0,
        note: 'Airport transfer + 2 ghante pehle pahunchna add karein.',
        steps: [
          'Nearest airport → $toName airport, IndiGo/Air India etc.',
          'Booking: Skyscanner / MakeMyTrip, 3-6 hafte pehle sasta milta hai.',
          'Airport se city center tak cab (₹400-900).',
        ],
        links: flightOk ? _links('flight', fromName, toName) : const [],
        available: flightOk,
        unavailableReason:
            'Sirf $d km ki doori hai — ${flightMinKm.round()} km se kam par flight '
            'ka fayda nahi, airport transfer me hi time lagega. Car, bus ya train sahi rahega.',
      ),
    );

    return options;
  }

  static int _bestIndex(
    List<TransportOption> options,
    double dist,
    int people,
    TravelStyle style,
  ) {
    if (options.isEmpty) return 0;
    var best = 0;
    var bestScore = double.infinity;
    for (var i = 0; i < options.length; i++) {
      final o = options[i];
      if (!o.available) continue;
      var s = o.oneWayCost + o.hours * 350;
      // 10 ghante se zyada travel = pura din kharab
      if (o.hours > 10) s += (o.hours - 10) * 1500;
      if (o.emoji == '🚆' && style == TravelStyle.comfort) s -= 250;
      if (o.emoji == '✈️' && dist < 500) s += 1200;
      if (o.emoji == '🚗' && people >= 3) s -= 400;
      if (s < bestScore) {
        bestScore = s;
        best = i;
      }
    }
    return best;
  }

  static List<BookingLink> _links(String kind, String from, String to) {
    final f = Uri.encodeComponent(from);
    final t = Uri.encodeComponent(to);
    final maps =
        'https://www.google.com/maps/dir/?api=1&origin=$f&destination=$t';
    switch (kind) {
      case 'bus':
        return [
          const BookingLink('redBus', 'https://www.redbus.in/'),
          const BookingLink('AbhiBus', 'https://www.abhibus.com/'),
          BookingLink('Maps', '$maps&travelmode=driving'),
        ];
      case 'train':
        return [
          const BookingLink(
            'IRCTC',
            'https://www.irctc.co.in/nget/train-search',
          ),
          const BookingLink('NTES', 'https://enquiry.indianrail.gov.in/'),
          BookingLink('Maps', '$maps&travelmode=transit'),
        ];
      case 'bike':
        return [
          BookingLink(
            'Bike rental dhoondho',
            'https://www.google.com/search?q=${Uri.encodeComponent('bike rental $from near me')}',
          ),
          BookingLink('Maps route', '$maps&travelmode=driving'),
        ];
      case 'cab':
        return [
          const BookingLink('Uber', 'https://m.uber.com/'),
          const BookingLink('Ola', 'https://book.olacabs.com/'),
          BookingLink('Maps', '$maps&travelmode=driving'),
        ];
      default:
        final q = Uri.encodeComponent('Flights from $from to $to');
        return [
          BookingLink(
            'Google Flights',
            'https://www.google.com/travel/flights?q=$q',
          ),
          const BookingLink(
            'MakeMyTrip',
            'https://www.makemytrip.com/flights/',
          ),
          BookingLink('Maps', '$maps&travelmode=driving'),
        ];
    }
  }

  // -------------------------------------------------------------- itinerary
  static List<DayPlan> _itinerary({
    required TripRequest request,
    required List<StopInput> stops,
    required List<PlanLeg> legs,
    required bool fallbackSpots,
  }) {
    final list = <DayPlan>[];
    var dayNo = 1;

    for (var s = 0; s < stops.length; s++) {
      final stop = stops[s];
      final isLastStop = s == stops.length - 1;
      final days = stop.days <= 0 ? 1 : stop.days;
      final city = stop.city.name;
      final leg = s < legs.length ? legs[s] : legs.last;
      final returnLeg = legs.where((l) => l.isReturn).toList();
      final returnMode = returnLeg.isNotEmpty
          ? returnLeg.first.best.mode
          : leg.best.mode;

      final spots = <String>[
        ...stop.city.spots,
        'Local market / bazaar',
        'Famous local food try karein',
        'City center walk',
      ];
      if (fallbackSpots) {
        spots.add('Ghumi-phiri ke liye best local spot');
      }
      var spotIndex = 0;
      String nextSpot() {
        final value = spots[spotIndex % spots.length];
        spotIndex++;
        return value;
      }

      final travelHeavy = leg.best.hours > 6;

      for (var d = 0; d < days; d++) {
        final isArrival = d == 0;
        final isDeparture = isLastStop && request.returnTrip && d == days - 1;

        if (isArrival && isDeparture) {
          list.add(
            DayPlan(dayNo, city, 'Pahunchna + wapas', [
              '${leg.best.mode} se $city ke liye nikalna',
              '${nextSpot()} aur ${nextSpot()}',
              'Dopahar me famous local khana',
              '$returnMode se ghar wapas',
            ]),
          );
        } else if (isArrival) {
          list.add(
            DayPlan(dayNo, city, '$city — pahunchna', [
              s == 0
                  ? '${leg.best.mode} se $city ke liye nikalna'
                  : '${leg.best.mode} se $city pahunchna',
              'Hotel check-in aur fresh hoke rest',
              travelHeavy
                  ? 'Shaam me hotel ke paas hi light walk + dinner'
                  : '${nextSpot()} dekhne jayein',
            ]),
          );
        } else if (isDeparture) {
          list.add(
            DayPlan(dayNo, city, 'Check-out + wapas', [
              'Subah checkout (11 baje se pehle)',
              '${nextSpot()} ka quick visit, agar time ho',
              '$returnMode se ghar wapas',
            ]),
          );
        } else {
          list.add(
            DayPlan(dayNo, city, '$city — ghumna-firna', [
              'Subah: ${nextSpot()}',
              'Dopahar: ${nextSpot()}',
              'Raat: local famous khana + rest',
            ]),
          );
        }
        dayNo++;
      }
    }

    if (list.isEmpty) {
      list.add(
        DayPlan(1, request.to, 'Plan', ['Destination ka naam check karein']),
      );
    }
    return list;
  }

  // ------------------------------------------------------------------ misc
  static String _tierName(int tier) {
    switch (tier) {
      case 1:
        return 'Metro';
      case 2:
        return 'Tourist';
      default:
        return 'Small town';
    }
  }

  static String _hotelArea(CityInfo? city) {
    final name = city?.name ?? 'city';
    switch (city?.tier ?? 2) {
      case 1:
        return '$name city center / metro ke paas';
      case 2:
        return '$name main market / tourist area';
      default:
        return '$name bus stand / main road ke paas';
    }
  }

  static const Set<String> _hillCities = {
    'Manali',
    'Shimla',
    'Leh',
    'Srinagar',
    'Darjeeling',
    'Gangtok',
    'Mussoorie',
    'Nainital',
    'Dharamshala',
    'Kodaikanal',
    'Ooty',
    'Munnar',
    'Mount Abu',
    'Khajjiar',
    'Wayanad',
  };

  static const Set<String> _coastalCities = {
    'Goa',
    'Panaji (Goa)',
    'Kochi',
    'Alappuzha',
    'Puri',
    'Visakhapatnam',
    'Chennai',
    'Mumbai',
    'Kanyakumari',
    'Daman',
    'Diu',
    'Port Blair',
    'Gokarna',
    'Pondicherry',
  };

  static String _seasonNote(int month, String city) {
    if (month >= 6 && month <= 9) {
      if (_hillCities.contains(city)) {
        return 'Monsoon hai — $city me landslide ho sakta hai, pahuchne se pehle road status zaroor check karein, raincoat lein.';
      }
      if (_coastalCities.contains(city)) {
        return 'Monsoon hai — samundar me nahana allowed nahi hota, ferry/water sports band ho sakte hain.';
      }
      return 'Monsoon hai — $city me baarish ka plan rakhein, umbrella aur light jacket lein.';
    }
    if (month >= 12 || month <= 2) {
      if (_hillCities.contains(city)) {
        return 'Sardi hai — $city me temperature freezing tak ja sakta hai, jacket, 3-4 layers aur gloves lein.';
      }
      if (_coastalCities.contains(city)) {
        return 'Sardi hai — $city me mausam suhana rehta hai, dopahar garmi aur raat thodi thandi, light jacket kaafi hai.';
      }
      return 'Sardi hai — $city me raat thandi hoti hai, warm kapde zaroor lein.';
    }
    if (month >= 3 && month <= 5) {
      if (_hillCities.contains(city)) {
        return 'Garmi hai — pahadi hone ki wajah se $city abhi sabse achha time hai, kapde halke rakhein.';
      }
      return 'Garmi hai — $city me dopahar ghumna bachein, subah-shaam plan karein aur paani saath rakhein.';
    }
    return 'Mausam thik rehta hai — $city ke liye achha time hai.';
  }
}
