import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cities.dart';
import '../data/curated.dart';
import '../data/photos.dart';
import '../format.dart';
import '../logic/planner.dart';
import '../models/trip.dart';
import '../services/route_service.dart';
import '../services/update_service.dart';
import '../storage/saved_trips.dart';
import '../theme.dart';
import '../widgets/scene_art.dart';
import 'packing_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _StopEntry {
  final TextEditingController controller;
  final FocusNode focus;
  int days;

  _StopEntry(String city, this.days)
    : controller = TextEditingController(text: city),
      focus = FocusNode();

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _Vibe {
  final String key;
  final String label;
  final String emoji;
  final int people;

  const _Vibe(this.key, this.label, this.emoji, this.people);
}

const List<_Vibe> _vibes = [
  _Vibe('solo', 'Solo', '🎒', 1),
  _Vibe('couple', 'Couple', '💞', 2),
  _Vibe('friends', 'Friends', '🧑‍🤝‍🧑', 4),
  _Vibe('family', 'Family', '👨‍👩‍👧', 5),
];

class _HomeScreenState extends State<HomeScreen> {
  final _fromCtrl = TextEditingController(text: 'Delhi');
  final _fromFocus = FocusNode();
  final List<_StopEntry> _stops = [_StopEntry('Jaipur', 3)];

  int _people = 2;
  bool _returnTrip = true;
  TravelStyle _style = TravelStyle.comfort;
  bool _loading = false;
  String _vibe = 'couple';
  String _destFilter = 'All';
  String _tripFilter = 'All';
  bool _showAllTrips = false;
  List<SavedTrip> _saved = const [];
  AppUpdate? _update;
  bool _checkingUpdate = false;
  late DateTime _startDate;
  late DateTime _endDate;

  int get _totalDays => _stops.fold(0, (sum, s) => sum + s.days);
  String get _origin =>
      _fromCtrl.text.trim().isEmpty ? 'Delhi' : _fromCtrl.text.trim();

  @override
  void initState() {
    super.initState();
    _startDate = _dateOnly(DateTime.now()).add(const Duration(days: 7));
    _endDate = _startDate.add(Duration(days: _totalDays - 1));
    _loadSaved();
    _checkUpdate();
  }

  /// App ke andar update: naya release mile to banner dikhao.
  Future<void> _checkUpdate({bool manual = false}) async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final update = await UpdateService.checkForUpdate(kAppVersion);
    if (!mounted) return;
    setState(() {
      _checkingUpdate = false;
      _update = update;
    });
    if (manual) {
      _snack(
        update == null
            ? 'App up to date hai (v$kAppVersion) ✅'
            : 'Naya version ${update.version} mil gaya! Upar banner se update karo.',
      );
    }
  }

  Future<void> _openUpdateDownload() async {
    final update = _update;
    if (update == null) return;
    try {
      final ok = await launchUrl(
        Uri.parse(update.downloadUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('no app');
    } catch (_) {
      _snack('Download link nahi khul paya — browser me try karein');
    }
  }

  Widget _updateBanner() {
    final update = _update!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFB35A22), Color(0xFFE07A3C)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Text('🎉', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Naya update aaya hai!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Version ${update.version} — tap karke download karo, phir Install dabana.',
                    style: const TextStyle(
                      color: Color(0xFFFFE8D9),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _checkingUpdate ? null : _openUpdateDownload,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF9A4A16),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Update',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  int get _tripDaysFromDates => _endDate.difference(_startDate).inDays + 1;

  void _syncEndDate() {
    _endDate = _startDate.add(Duration(days: _totalDays - 1));
  }

  /// End date badalne par total din har stops me proportion me baanto.
  void _applyTripDays(int want) {
    if (_stops.isEmpty) return;
    final tripDays = want.clamp(_stops.length, 30);
    final weights = _stops.map((e) => e.days).toList();
    var totalW = weights.fold<int>(0, (a, b) => a + b);
    if (totalW <= 0) totalW = _stops.length;
    final alloc = <int>[];
    var sum = 0;
    for (var i = 0; i < _stops.length; i++) {
      var v = (tripDays * weights[i] / totalW).floor();
      if (v < 1) v = 1;
      alloc.add(v);
      sum += v;
    }
    while (sum > tripDays) {
      var idx = -1;
      var bestV = 1;
      for (var i = 0; i < alloc.length; i++) {
        if (alloc[i] > bestV) {
          bestV = alloc[i];
          idx = i;
        }
      }
      if (idx < 0) break;
      alloc[idx]--;
      sum--;
    }
    while (sum < tripDays) {
      var idx = 0;
      var bestRem = -1e9;
      for (var i = 0; i < alloc.length; i++) {
        final rem = tripDays * weights[i] / totalW - alloc[i];
        if (rem > bestRem) {
          bestRem = rem;
          idx = i;
        }
      }
      alloc[idx]++;
      sum++;
    }
    for (var i = 0; i < _stops.length; i++) {
      _stops[i].days = alloc[i];
    }
  }

  Future<void> _pickStartDate() async {
    final now = _dateOnly(DateTime.now());
    final length = _endDate.difference(_startDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate.isBefore(now) ? now : _startDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 330)),
      helpText: 'Kab se jana hai?',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = _dateOnly(picked);
      _endDate = _startDate.add(length);
    });
  }

  Future<void> _pickEndDate() async {
    final now = _dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Kab tak wapas aana hai?',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _endDate = _dateOnly(picked);
      _applyTripDays(_tripDaysFromDates);
    });
  }

  Widget _dateField({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: kCream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDED4C2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, size: 18, color: kBrand),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 9, color: kMuted),
                  ),
                  Text(
                    formatDateShort(date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded, color: kMuted),
          ],
        ),
      ),
    );
  }

  Future<void> _loadSaved() async {
    final trips = await TripStore.load();
    if (mounted) setState(() => _saved = trips);
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _fromFocus.dispose();
    for (final stop in _stops) {
      stop.dispose();
    }
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _addStop() {
    if (_stops.length >= 4) return;
    setState(() {
      _stops.add(_StopEntry('', 2));
      _syncEndDate();
    });
  }

  void _removeStop(int index) {
    if (_stops.length <= 1) return;
    final removed = _stops.removeAt(index);
    setState(() {
      _syncEndDate();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _replaceStops(List<({String city, int days})> items) {
    final old = List<_StopEntry>.of(_stops);
    _stops
      ..clear()
      ..addAll(items.map((item) => _StopEntry(item.city, item.days)));
    setState(() {
      _syncEndDate();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final stop in old) {
        stop.dispose();
      }
    });
  }

  void _setVibe(String key) {
    final vibe = _vibes.firstWhere((v) => v.key == key);
    setState(() {
      _vibe = key;
      _people = vibe.people;
    });
  }

  Future<void> _plan() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    final from = _fromCtrl.text.trim();
    final cities = _stops.map((s) => s.controller.text.trim()).toList();

    if (from.isEmpty || cities.any((c) => c.isEmpty)) {
      _snack('Departure aur har destination ka naam likhein');
      return;
    }
    for (var i = 0; i < cities.length; i++) {
      final prev = i == 0 ? from : cities[i - 1];
      if (cities[i].toLowerCase() == prev.toLowerCase()) {
        _snack('Do lagatar same shehar nahi ho sakte');
        return;
      }
    }
    if (_totalDays > 30) {
      _snack('30 din se zada ka plan abhi support nahi hai');
      return;
    }

    setState(() => _loading = true);
    try {
      final route = await RouteService.resolveTrip(
        from: from,
        stops: cities,
        returnHome: _returnTrip,
      );
      if (!mounted) return;

      if (route.totalKm < 2) {
        setState(() => _loading = false);
        _snack('Shehar ka naam clear likhein — distance 0 aa raha hai');
        return;
      }

      final request = TripRequest(
        from: route.origin.name,
        stops: [
          for (var i = 0; i < route.stops.length; i++)
            TripStop(city: route.stops[i].name, days: _stops[i].days),
        ],
        travellers: _people,
        returnTrip: _returnTrip,
        style: _style,
        startDate: _startDate,
      );

      final plan = Planner.build(
        request: request,
        legs: [
          for (final leg in route.legs)
            LegInput(
              fromCity: leg.fromCity,
              toCity: leg.toCity,
              distanceKm: leg.distanceKm,
              live: leg.live,
              isReturn: leg.isReturn,
            ),
        ],
        stops: [
          for (var i = 0; i < route.stops.length; i++)
            StopInput(route.stops[i], _stops[i].days),
        ],
      );

      await TripStore.add(
        SavedTrip(
          request: request,
          legs: [
            for (final leg in route.legs)
              SavedLeg(
                fromName: leg.fromCity.name,
                toName: leg.toCity.name,
                km: leg.distanceKm,
                live: leg.live,
                isReturn: leg.isReturn,
              ),
          ],
          savedAt: DateTime.now(),
        ),
      );
      await _loadSaved();

      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ResultScreen(plan: plan)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack('Plan nahi ban paya, thodi der baad try karein');
    }
  }

  Future<void> _openSaved(SavedTrip trip) async {
    final stops = [
      for (final stop in trip.request.stops)
        StopInput(
          findCity(stop.city) ?? CityInfo(stop.city, 22, 79, 2, const []),
          stop.days,
        ),
    ];
    final legs = trip.legs.map((l) => l.toInput()).toList();
    final plan = Planner.build(request: trip.request, legs: legs, stops: stops);
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ResultScreen(plan: plan)));
  }

  void _startDestination(CuratedDestination dest) {
    if (_fromCtrl.text.trim().isEmpty) _fromCtrl.text = 'Delhi';
    if (_fromCtrl.text.trim().toLowerCase() == dest.city.toLowerCase()) {
      _snack('Origin aur destination same hai — doosra shehar chunein');
      return;
    }
    _replaceStops([(city: dest.city, days: dest.days)]);
    _plan();
  }

  void _startTrip(CuratedTrip trip) {
    if (_fromCtrl.text.trim().isEmpty) _fromCtrl.text = 'Delhi';
    final first = trip.stops.isEmpty ? '' : trip.stops.first.city;
    if (_fromCtrl.text.trim().toLowerCase() == first.toLowerCase()) {
      _snack('Is trip ka pehla shehar hi origin hai — doosra trip chunein');
      return;
    }
    _replaceStops([
      for (final stop in trip.stops) (city: stop.city, days: stop.days),
    ]);
    setState(() {
      _style = trip.style;
      _people = trip.people;
      _returnTrip = true;
    });
    _plan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _topBar(),
              if (_update != null) _updateBanner(),
              _hero(),
              Transform.translate(
                offset: const Offset(0, -58),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _formCard(),
                    ),
                    const SizedBox(height: 4),
                    _destinationsSection(),
                    _howSection(),
                    _tripsSection(),
                    _toolkitSection(),
                    if (_saved.isNotEmpty) _savedSection(),
                    _footer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ nav
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kBrandDark, Color(0xFF17806A)],
              ),
              borderRadius: BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color: kBrandDark.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Text('🧭', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Safar', style: displayStyle(size: 24, height: 1)),
                const Text(
                  'AAPKA TRIP. AAPKA VIBE.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: kMuted,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: kSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'No login · ₹0 fee',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- hero
  Widget _hero() {
    final leh = kTrips.firstWhere((t) => t.id == 'leh-adrenaline');
    final lake = kTrips.firstWhere((t) => t.id == 'lake-affair');
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 78),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082F27), kBrandDark, Color(0xFF10604D)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kAccent.withOpacity(0.22),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _TopoPainter())),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'INDIA KA APNA TRIP PLANNER',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  color: Color(0xFFF0C48C),
                ),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Aapka trip.\nAapka ',
                      style: displayStyle(
                        size: 38,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    TextSpan(
                      text: 'vibe',
                      style: displayStyle(
                        size: 38,
                        color: const Color(0xFFF2A66B),
                        height: 1.0,
                        italic: true,
                      ),
                    ),
                    TextSpan(
                      text: '.\nSafar ka plan.',
                      style: displayStyle(
                        size: 38,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Solo ho, couple ho ya poora group — shehar, din aur budget batao. '
                'Safar rasta, hotel, kharcha aur din-wise plan ek hi jagah bana deta hai.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Color(0xFFCFE3DA),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  _HeroStat(value: '100+', label: 'shehar'),
                  SizedBox(width: 22),
                  _HeroStat(value: '4', label: 'transport'),
                  SizedBox(width: 22),
                  _HeroStat(value: '₹0', label: 'fee'),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 138,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _heroMiniCard(leh, 'Adventure'),
                    const SizedBox(width: 10),
                    _heroMiniCard(lake, 'Honeymoon'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroMiniCard(CuratedTrip trip, String tag) {
    return GestureDetector(
      onTap: _loading ? null : () => _startTrip(trip),
      child: Container(
        width: 196,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SceneArt(
              kind: trip.scene,
              photoAsset: trip.stops.isEmpty
                  ? null
                  : kCityPhotos[trip.stops.first.city.toLowerCase()],
              title: trip.routeLabel,
              tag: tag,
              emoji: trip.emoji,
              height: 84,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: 6),
            Text(
              trip.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(size: 15, color: Colors.white),
            ),
            Text(
              '${trip.days} din · ${money(tripPrice(trip, _origin))}/person',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: Color(0xFFA9C8BC)),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- form
  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kLine),
        boxShadow: [
          BoxShadow(
            color: kInk.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Apna trip banao',
                  style: displayStyle(size: 22, height: 1.1),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3EE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Total $_totalDays din',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: kBrandDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _label('Kahan se'),
          _cityField(
            key: ObjectKey(_fromCtrl),
            controller: _fromCtrl,
            focusNode: _fromFocus,
            icon: Icons.my_location_rounded,
            hint: 'Jaise Delhi',
          ),
          const SizedBox(height: 14),
          _label('Kab se — kab tak jana hai'),
          Row(
            children: [
              Expanded(
                child: _dateField(
                  label: 'Jaane ki date',
                  date: _startDate,
                  onTap: _pickStartDate,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dateField(
                  label: 'Wapas ki date',
                  date: _endDate,
                  onTap: _pickEndDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '$_tripDaysFromDates din ka trip • Wapas ki date badlo to har shehar ke din apne aap adjust ho jayenge',
            style: const TextStyle(fontSize: 10, color: kMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Kahan-kahan jana hai',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: kMuted,
                ),
              ),
              const Spacer(),
              Text(
                '${_stops.length}/4 shehar',
                style: const TextStyle(fontSize: 10.5, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...List.generate(_stops.length, (index) => _stopCard(index)),
          if (_stops.length < 4)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: OutlinedButton.icon(
                onPressed: _addStop,
                icon: const Icon(Icons.add_location_alt_rounded, size: 17),
                label: const Text('Ek aur shehar add karein'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kBrand,
                  side: const BorderSide(color: Color(0xFFCBBEA9)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 42),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Popular:',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
              ...[
                'Goa',
                'Jaipur',
                'Manali',
                'Udaipur',
                'Rishikesh',
                'Leh',
                'Raipur',
              ].map(
                (name) => _chip(
                  name,
                  selected: false,
                  onTap: () => setState(() {
                    _stops.first.controller.text = name;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          _label('Trip vibe'),
          Row(
            children: [
              for (final vibe in _vibes)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: vibe.key == _vibes.last.key ? 0 : 6,
                    ),
                    child: _vibeButton(vibe),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people_alt_rounded, size: 18, color: kBrand),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kitne log jayenge',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Hotel rooms isi se tay honge',
                      style: TextStyle(fontSize: 10, color: kMuted),
                    ),
                  ],
                ),
              ),
              _compactStepper(
                value: _people,
                min: 1,
                max: 12,
                suffix: 'log',
                onChanged: (v) => setState(() => _people = v),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: kCream,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Text('🔁', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Wapas ghar aana bhi hai',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
                Switch(
                  value: _returnTrip,
                  activeColor: kBrand,
                  onChanged: (v) => setState(() => _returnTrip = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _label('Travel style'),
          Row(
            children: TravelStyle.values.map((style) {
              final selected = style == _style;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _style = style),
                  child: Container(
                    margin: EdgeInsets.only(
                      right: style == TravelStyle.premium ? 0 : 7,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFE8F3EE) : kCream,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: selected ? kBrand : const Color(0xFFE2D8C7),
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          style.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: selected ? kBrandDark : kInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          style.hint,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 9,
                            height: 1.25,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _plan,
              style: ElevatedButton.styleFrom(
                backgroundColor: kBrand,
                foregroundColor: Colors.white,
                disabledBackgroundColor: kBrand.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.4,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Plan banao',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.arrow_forward_rounded, size: 19),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Rates estimate hain — booking se pehle actual price check karein.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: kMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stopCard(int index) {
    final stop = _stops[index];
    return Container(
      key: ObjectKey(stop),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(9, 8, 5, 7),
      decoration: BoxDecoration(
        color: kCream,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7DDCB)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3EE),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: kBrandDark,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _cityField(
                  key: ObjectKey(stop.controller),
                  controller: stop.controller,
                  focusNode: stop.focus,
                  icon: Icons.place_rounded,
                  hint: 'Jaise Jaipur',
                ),
              ),
              if (_stops.length > 1)
                IconButton(
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removeStop(index),
                  icon: const Icon(Icons.close_rounded, size: 17),
                ),
            ],
          ),
          Row(
            children: [
              const SizedBox(width: 30),
              const Text(
                'Yahan ke din',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
              const Spacer(),
              _compactStepper(
                value: stop.days,
                min: 1,
                max: 15,
                suffix: 'din',
                onChanged: (v) => setState(() {
                  stop.days = v;
                  _syncEndDate();
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 5, left: 2),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
        color: Color(0xFF9A8A75),
      ),
    ),
  );

  Widget _cityField({
    Key? key,
    required TextEditingController controller,
    required FocusNode focusNode,
    required IconData icon,
    required String hint,
  }) {
    return RawAutocomplete<String>(
      key: key,
      textEditingController: controller,
      focusNode: focusNode,
      optionsBuilder: (TextEditingValue value) => citySuggestions(value.text),
      optionsViewOpenDirection: OptionsViewOpenDirection.down,
      fieldViewBuilder: (context, textController, fn, onFieldSubmitted) {
        return TextField(
          controller: textController,
          focusNode: fn,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 17, color: kMuted),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 34,
              minHeight: 20,
            ),
            isDense: true,
            filled: true,
            fillColor: kPaper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFDED4C2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFDED4C2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: kBrand, width: 1.5),
            ),
          ),
          onSubmitted: (_) => onFieldSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            color: kPaper,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 210, maxWidth: 300),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.location_city_rounded,
                      size: 17,
                      color: kBrand,
                    ),
                    title: Text(option, style: const TextStyle(fontSize: 12.5)),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _vibeButton(_Vibe vibe) {
    final on = _vibe == vibe.key;
    return GestureDetector(
      onTap: () => _setVibe(vibe.key),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFE8F3EE) : kCream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: on ? kBrand : const Color(0xFFE2D8C7),
            width: on ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(vibe.emoji, style: const TextStyle(fontSize: 17)),
            const SizedBox(height: 2),
            Text(
              vibe.label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: on ? kBrandDark : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactStepper({
    required int value,
    required int min,
    required int max,
    required String suffix,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepBtn(
          Icons.remove_rounded,
          value > min ? () => onChanged(value - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              Text(suffix, style: const TextStyle(fontSize: 8, color: kMuted)),
            ],
          ),
        ),
        _stepBtn(
          Icons.add_rounded,
          value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback? onTap) {
    final enabled = onTap != null;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFE8F3EE) : const Color(0xFFF0EAE0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? kBrandDark : const Color(0xFFB9AE9D),
        ),
      ),
    );
  }

  // ----------------------------------------------------------- destinations
  Widget _destinationsSection() {
    final list = _destFilter == 'All'
        ? kDestinations
        : kDestinations.where((d) => d.category == _destFilter).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _sectionHead(
              'PLACES YOU WILL BRAG ABOUT',
              'Jagah jo yaad rahengi',
              'Woh spots jahan se photos nahi, kahaniyan wapas aati hain. Card tap karo — plan turant ban jayega.',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final cat in kDestinationFilters)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _chip(
                      cat,
                      selected: _destFilter == cat,
                      onTap: () => setState(() => _destFilter = cat),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 282,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _destCard(list[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _destCard(CuratedDestination dest) {
    final price = destinationPrice(dest, _origin);
    return GestureDetector(
      onTap: () => _startDestination(dest),
      child: Container(
        width: 232,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: kPaper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SceneArt(
              kind: dest.scene,
              photoAsset: kCityPhotos[dest.city.toLowerCase()],
              title: dest.city,
              tag: dest.category,
              emoji: dest.emoji,
              height: 132,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dest.city,
                          style: displayStyle(size: 21, height: 1.1),
                        ),
                      ),
                      const Text(
                        '↗',
                        style: TextStyle(
                          fontSize: 14,
                          color: kAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dest.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: kMuted,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Container(height: 1, color: kLine),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          '${dest.days} din · ${dest.days - 1} raat',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF9A8A75),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            price == null ? '—' : money(price),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: kBrandDark,
                            ),
                          ),
                          Text(
                            price == null ? 'shehar' : 'per person',
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: kMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- how
  Widget _howSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 34, 16, 0),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kBrandDark, kBrand],
          ),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              bottom: -34,
              child: Text(
                '🧭',
                style: TextStyle(
                  fontSize: 150,
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOW IT WORKS',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.7,
                      color: Color(0xFFF0C48C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Teen step. Bas.',
                    style: displayStyle(size: 27, color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Koi login nahi, koi package pressure nahi. Aap decide karo, '
                    'Safar hisaab aur plan ready rakhe.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFFBAD5CB),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _howStep(
                    '01',
                    'Batao kahan jana hai',
                    'Origin, 1-4 shehar, har jagah ke din aur trip vibe.',
                  ),
                  _howStep(
                    '02',
                    'Plan + kharcha dekho',
                    'Bus/train/cab/flight, hotel, khana, local taxi — sabka estimate.',
                  ),
                  _howStep(
                    '03',
                    'Book karo, nikal padho',
                    'Booking links, packing list, kharche tracker aur PDF saath le jao.',
                    last: true,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _plan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPaper,
                        foregroundColor: kBrandDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'Apna plan shuru karo →',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _howStep(String no, String title, String text, {bool last = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: last ? 0 : 10),
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(last ? 0 : 0.18)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              no,
              style: displayStyle(
                size: 21,
                color: const Color(0xFFF2A66B),
                height: 1,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: Color(0xFFB9D3C9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- trips
  Widget _tripsSection() {
    final list = _tripFilter == 'All'
        ? kTrips
        : kTrips.where((t) => t.tags.contains(_tripFilter)).toList();
    final visible = _showAllTrips ? list : list.take(4).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _sectionHead(
              'READY-MADE, PHIR BHI AAPKA',
              'Bas ek tap, poora trip',
              'Yeh routes logon ne pasand kiye. Kholo, apne hisaab se origin/style badlo — plan phir bhi aapka.',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final tag in kTripFilters)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _chip(
                      tag,
                      selected: _tripFilter == tag,
                      onTap: () => setState(() {
                        _tripFilter = tag;
                        _showAllTrips = false;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: kPaper,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kLine),
                ),
                child: const Text(
                  'Is filter me abhi koi trip nahi. Doosra vibe chunein.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: kMuted),
                ),
              ),
            )
          else
            for (final trip in visible)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _tripCard(trip),
              ),
          if (list.length > 4)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton(
                onPressed: () => setState(() => _showAllTrips = !_showAllTrips),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kBrand,
                  side: const BorderSide(color: Color(0xFFCBBEA9)),
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  _showAllTrips
                      ? 'Kam dikhao'
                      : 'Sabhi ${list.length} trips dekhein',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tripCard(CuratedTrip trip) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SceneArt(
            kind: trip.scene,
            photoAsset: trip.stops.isEmpty
                ? null
                : kCityPhotos[trip.stops.first.city.toLowerCase()],
            title: trip.routeLabel,
            tag: trip.tags.first,
            emoji: trip.emoji,
            height: 118,
            borderRadius: BorderRadius.zero,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final tag in trip.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: kSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Color(0xFF7A5836),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(trip.title, style: displayStyle(size: 23, height: 1.1)),
                const SizedBox(height: 3),
                Text(
                  trip.stops.map((s) => s.city).join('  →  '),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: kBrand,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  trip.blurb,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: Color(0xFF4E5E56),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '🛏 ${trip.nightsLabel} · ${trip.days} din',
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final item in trip.inclusions)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: kSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B5B45),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(height: 1, color: kLine),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_origin se · per person',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF9A8A75),
                            ),
                          ),
                          Text(
                            '${money(tripPrice(trip, _origin))} se shuru',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: kBrandDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        onPressed: _loading ? null : () => _startTrip(trip),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kBrand,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text(
                          'Plan kholo →',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- toolkit
  Widget _toolkitSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHead(
            'SIRF PLAN NAHI',
            'Poora travel toolkit',
            'Plan banane ke baad bhi Safar kaam aata hai — trip ke dauran bhi.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _toolCard(
                  '🔗',
                  'Booking links',
                  'Bus, train, cab aur flight — seedha booking page.',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _toolCard(
                  '🧳',
                  'Packing list',
                  '30+ items, tick karte jao, phone me save.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PackingScreen()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _toolCard(
                  '🧾',
                  'Kharche ka tracker',
                  'Budget vs actual — plan banao phir khulega.',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _toolCard(
                  '📄',
                  'PDF / share',
                  'Pura plan PDF me — WhatsApp par bhejo.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toolCard(
    String emoji,
    String title,
    String text, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kPaper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              text,
              style: const TextStyle(fontSize: 10, height: 1.4, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- saved
  Widget _savedSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHead(
            'WAPAS KAHIN SE SHURU KAREIN',
            'Pichle plans',
            'Aapke saved plans sirf is phone me rehte hain.',
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < _saved.length; index++)
            _savedCard(index, _saved[index]),
        ],
      ),
    );
  }

  Widget _savedCard(int index, SavedTrip trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: kLine),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        onTap: () => _openSaved(trip),
        leading: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kSoft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Text('🧭', style: TextStyle(fontSize: 17)),
        ),
        title: Text(
          trip.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          trip.subtitle,
          style: const TextStyle(fontSize: 10.5, color: kMuted),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close_rounded, size: 17),
          tooltip: 'Remove',
          onPressed: () async {
            await TripStore.removeAt(index);
            _loadSaved();
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------- footer
  Widget _footer() {
    return Container(
      margin: const EdgeInsets.only(top: 34),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 30),
      decoration: const BoxDecoration(
        color: Color(0xFFF4EEE3),
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Safar', style: displayStyle(size: 24, height: 1)),
          const SizedBox(height: 4),
          const Text(
            'Kahan jana hai, kitne din, kitne log — plan aur poora kharcha ek jagah. '
            'Rates estimate hain, booking se pehle actual price check karein.',
            style: TextStyle(fontSize: 11, height: 1.55, color: kMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              Text(
                'No login',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: kBrand,
                ),
              ),
              Text('•', style: TextStyle(fontSize: 10, color: kMuted)),
              Text(
                '₹0 planning fee',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: kBrand,
                ),
              ),
              Text('•', style: TextStyle(fontSize: 10, color: kMuted)),
              Text(
                'Data phone me hi',
                style: TextStyle(fontSize: 10, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _checkingUpdate
                  ? null
                  : () => _checkUpdate(manual: true),
              icon: const Icon(Icons.system_update_rounded, size: 16),
              label: Text(
                _checkingUpdate
                    ? 'Update check ho raha hai...'
                    : 'Update check karo (abhi v$kAppVersion)',
              ),
              style: TextButton.styleFrom(
                foregroundColor: kBrand,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Developed by Rahul',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- common
  Widget _sectionHead(String eyebrow, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: eyebrowStyle),
        const SizedBox(height: 6),
        Text(title, style: displayStyle(size: 28)),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, height: 1.5, color: kMuted),
        ),
      ],
    );
  }

  Widget _chip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? kBrandDark : kPaper,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? kBrandDark : kLine),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : kInk,
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: displayStyle(size: 20, color: Colors.white, height: 1.1),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: Color(0xFFA9C8BC)),
        ),
      ],
    );
  }
}

class _TopoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final w = size.width;
    for (var i = 0; i < 5; i++) {
      final y = size.height * (0.18 + i * 0.17);
      final path = Path()..moveTo(-20, y);
      path.cubicTo(w * 0.22, y - 46, w * 0.4, y + 46, w * 0.6, y - 10);
      path.cubicTo(w * 0.78, y - 52, w * 0.9, y + 34, w + 20, y - 6);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
