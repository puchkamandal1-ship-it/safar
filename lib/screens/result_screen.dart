import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cities.dart';
import '../data/foods.dart';
import '../data/photos.dart';
import '../format.dart';
import '../models/trip.dart';
import '../services/pdf_service.dart';
import '../services/weather_service.dart';
import '../theme.dart';
import 'expenses_screen.dart';
import 'packing_screen.dart';

class ResultScreen extends StatefulWidget {
  final TripPlan plan;

  const ResultScreen({super.key, required this.plan});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final List<int> _selected;
  TripPlan get plan => widget.plan;
  Map<String, Map<String, WeatherDay>> _weatherByCity = {};
  bool _weatherLoading = true;

  DateTime get _tripStart {
    final start = plan.request.startDate;
    if (start != null) return DateTime(start.year, start.month, start.day);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _loadWeather() async {
    final cities = <String>{};
    for (final day in plan.itinerary) {
      cities.add(day.city);
    }
    final result = <String, Map<String, WeatherDay>>{};
    for (final city in cities) {
      final info = findCity(city);
      if (info == null) continue;
      result[city] = await WeatherService.fetch(info);
    }
    if (!mounted) return;
    setState(() {
      _weatherByCity = result;
      _weatherLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _selected = [
      for (final leg in plan.legs)
        leg.options.isEmpty
            ? 0
            : leg.recommendedIndex.clamp(0, leg.options.length - 1),
    ];
    _loadWeather();
  }

  /// User ne jo transport chuna hai, usi hisaab se budget adjust karo.
  /// Buffer (8%) transport ke saath badalta hai, baaki kharcha wahi rehta hai.
  TripPlan get _adjustedPlan {
    if (_selected.isEmpty) return plan;
    var changed = false;
    var selectedTransport = 0.0;
    var bestTransport = 0.0;
    final legs = <PlanLeg>[];
    for (var i = 0; i < plan.legs.length; i++) {
      final leg = plan.legs[i];
      var sel = i < _selected.length && leg.options.isNotEmpty
          ? _selected[i].clamp(0, leg.options.length - 1)
          : leg.recommendedIndex;
      // Kabhi bhi Not available option select nahi hona chahiye.
      if (leg.options.isNotEmpty && !leg.options[sel].available) {
        sel = leg.recommendedIndex;
      }
      if (sel != leg.recommendedIndex) changed = true;
      if (!leg.options.isEmpty) {
        selectedTransport += leg.options[sel].oneWayCost;
        bestTransport += leg.best.oneWayCost;
      }
      legs.add(
        PlanLeg(
          fromCity: leg.fromCity,
          toCity: leg.toCity,
          distanceKm: leg.distanceKm,
          options: leg.options,
          recommendedIndex: sel,
          liveDistance: leg.liveDistance,
          isReturn: leg.isReturn,
        ),
      );
    }
    if (!changed) return plan;
    final delta = selectedTransport - bestTransport;
    final costs = <CostLine>[];
    for (final c in plan.costs) {
      if (c.label.startsWith('Transport')) {
        costs.add(CostLine(c.label, selectedTransport, note: c.note));
      } else if (c.label.startsWith('Buffer')) {
        costs.add(CostLine(c.label, c.amount + delta * 0.08, note: c.note));
      } else {
        costs.add(c);
      }
    }
    final total = costs.fold<double>(0, (sum, c) => sum + c.amount);
    return TripPlan(
      request: plan.request,
      legs: legs,
      hotels: plan.hotels,
      distanceKm: plan.distanceKm,
      costs: costs,
      total: total,
      itinerary: plan.itinerary,
      tips: plan.tips,
      seasonNote: plan.seasonNote,
      liveDistance: plan.liveDistance,
    );
  }

  void _selectOption(int legIndex, int optionIndex) {
    if (legIndex < 0 ||
        legIndex >= _selected.length ||
        _selected[legIndex] == optionIndex ||
        !plan.legs[legIndex].options[optionIndex].available) {
      return;
    }
    setState(() => _selected[legIndex] = optionIndex);
    final mode = plan.legs[legIndex].options[optionIndex].mode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$mode select ho gaya — naya total ${money(_adjustedPlan.total)}',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aapka plan'),
        actions: [
          IconButton(
            tooltip: 'Copy plan',
            onPressed: () => _copyPlan(context),
            icon: const Icon(Icons.copy_all_rounded),
          ),
          IconButton(
            tooltip: 'PDF share',
            onPressed: () => _sharePdf(context),
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _routeHeader(context),
            const SizedBox(height: 12),
            _toolsRow(context),
            const SizedBox(height: 18),
            _sectionTitle(
              'Mausam (Weather)',
              'Aapki dates ke hisaab se har destination ka forecast',
            ),
            const SizedBox(height: 8),
            _weatherSection(),
            const SizedBox(height: 18),
            _sectionTitle('Kaise pahunchein', _transportSubtitle()),
            const SizedBox(height: 4),
            ..._allLegs(context),
            const SizedBox(height: 14),
            _sectionTitle('Hotel', 'Kahan rukna hai'),
            const SizedBox(height: 8),
            _hotelSection(context),
            const SizedBox(height: 18),
            _sectionTitle('Kharcha', 'Pura budget ek nazar me'),
            const SizedBox(height: 8),
            _budgetCard(),
            const SizedBox(height: 18),
            _sectionTitle('Din-wise plan', 'Kya karna hai, kis din'),
            const SizedBox(height: 8),
            _itinerary(),
            const SizedBox(height: 18),
            _sectionTitle('Dhyan rakhein', ''),
            const SizedBox(height: 8),
            _tipsCard(),
            const SizedBox(height: 18),
            _sectionTitle(
              'Ghumne ki jagah + Famous khana',
              'Har destination ki best jagah aur wahan ka mashhoor khana',
            ),
            const SizedBox(height: 8),
            _exploreSection(),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _copyPlan(context),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8F3EE),
                        foregroundColor: kBrandDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _sharePdf(context),
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: const Text('PDF share'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBrand,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ route header
  Widget _routeHeader(BuildContext context) {
    final req = plan.request;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kBrandDark, kBrand],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.routeLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(size: 21, color: Colors.white, height: 1.2),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(Icons.straighten_rounded, '${plan.distanceKm.round()} km'),
              _pill(Icons.calendar_today_rounded, '${req.days} din'),
              _pill(Icons.people_alt_rounded, '${req.travellers} log'),
              _pill(Icons.tune_rounded, req.style.label),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                plan.liveDistance
                    ? Icons.wifi_rounded
                    : Icons.offline_bolt_rounded,
                size: 13,
                color: const Color(0xFFCFE7E0),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  plan.liveDistance
                      ? 'Live road distance (OSRM)'
                      : 'Approx distance — internet par aur accurate hoga',
                  style: const TextStyle(
                    color: Color(0xFFCFE7E0),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: () => _launch(context, _mapsUrl()),
              icon: const Icon(Icons.map_rounded, size: 17),
              label: const Text(
                'Google Maps me route kholo',
                style: TextStyle(fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _toolsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _tool(
            icon: Icons.luggage_rounded,
            label: 'Packing',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PackingScreen()),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _tool(
            icon: Icons.receipt_long_rounded,
            label: 'Kharche',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExpensesScreen(plan: _adjustedPlan),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _tool(
            icon: Icons.picture_as_pdf_rounded,
            label: 'PDF',
            onTap: () => _sharePdf(context),
          ),
        ),
      ],
    );
  }

  Widget _tool({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kLine),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: kBrand),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ weather
  Widget _weatherSection() {
    if (_weatherLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: kBrand),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Har destination ka mausam lad raha hai...',
                style: TextStyle(fontSize: 12.5, color: kMuted),
              ),
            ),
          ],
        ),
      );
    }
    final byCity = <String, List<DateTime>>{};
    for (var i = 0; i < plan.itinerary.length; i++) {
      final day = plan.itinerary[i];
      final date = _tripStart.add(Duration(days: i));
      byCity.putIfAbsent(day.city, () => []).add(date);
    }
    if (byCity.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final entry in byCity.entries)
          _weatherCityCard(entry.key, entry.value),
      ],
    );
  }

  Widget _weatherCityCard(String city, List<DateTime> dates) {
    final weather = _weatherByCity[city];
    final hasAny =
        weather != null && dates.any((d) => weather.containsKey(dateKey(d)));
    final anyRain =
        weather != null &&
        dates.any((d) => weather[dateKey(d)]?.isRainy ?? false);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌤️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$city ka mausam',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${formatDateShort(dates.first)} — ${formatDateShort(dates.last)}',
                style: const TextStyle(fontSize: 10, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (!hasAny)
            const Text(
              'Is shehar ka mausam abhi nahi mil paya — internet chalu karke plan dobara kholein to dikhega.',
              style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.4),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final date in dates)
                  _weatherChip(date, weather?[dateKey(date)]),
              ],
            ),
          if (anyRain) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.umbrella_rounded, size: 15, color: kAccent),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'In dinon me barish ho sakti hai — umbrella / raincoat saath rakhein.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF8A6321)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _weatherChip(DateTime date, WeatherDay? weather) {
    return Container(
      constraints: const BoxConstraints(minWidth: 82),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: kCream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            formatDateShort(date),
            style: const TextStyle(fontSize: 9.5, color: kMuted),
          ),
          const SizedBox(height: 4),
          if (weather == null)
            const Text(
              '🌡️ —',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            )
          else ...[
            Text(weather.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(
              '${weather.maxTemp.round()}° / ${weather.minTemp.round()}°',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: kBrandDark,
              ),
            ),
            Text(
              weather.label,
              style: const TextStyle(fontSize: 9.5, color: kMuted),
            ),
          ],
          if (weather == null)
            const Text(
              'baad me milega',
              style: TextStyle(fontSize: 9.5, color: kMuted),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- transport
  String _transportSubtitle() {
    if (plan.legs.length <= 1) {
      return 'Tap karke transport chuno — grey card Not available hai';
    }
    return '${plan.legs.length} leg — har leg par available transport chuno';
  }

  List<Widget> _allLegs(BuildContext context) {
    final widgets = <Widget>[];
    for (var legIndex = 0; legIndex < plan.legs.length; legIndex++) {
      final leg = plan.legs[legIndex];
      widgets.add(_legHeader(leg));
      for (var i = 0; i < leg.options.length; i++) {
        widgets.add(_optionCard(context, leg, legIndex, i));
      }
    }
    return widgets;
  }

  Widget _legHeader(PlanLeg leg) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6, left: 2),
      child: Row(
        children: [
          Icon(
            leg.isReturn
                ? Icons.keyboard_return_rounded
                : Icons.trip_origin_rounded,
            size: 14,
            color: leg.isReturn ? kAccent : kBrand,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              leg.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${leg.distanceKm.round()} km',
            style: const TextStyle(fontSize: 11, color: kMuted),
          ),
        ],
      ),
    );
  }

  Widget _optionCard(
    BuildContext context,
    PlanLeg leg,
    int legIndex,
    int index,
  ) {
    final option = leg.options[index];
    final available = option.available;
    final isBest = available && index == leg.recommendedIndex;
    final isSelected =
        available &&
        legIndex < _selected.length &&
        _selected[legIndex] == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: available ? Colors.white : const Color(0xFFF4F1E9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? kBrand : kLine,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('opt-$legIndex-$index'),
          onExpansionChanged: (expanded) {
            if (expanded && available) _selectOption(legIndex, index);
          },
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE8F3EE)
                  : available
                  ? kCream
                  : const Color(0xFFEAE4D6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Opacity(
              opacity: available ? 1 : 0.45,
              child: Text(option.emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  option.mode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: available ? kInk : kMuted,
                  ),
                ),
              ),
              if (!available) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE9E4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Not available',
                    style: TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              if (isBest) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: kBrand,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Best',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
              if (isSelected) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '✓ Chuna gaya',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              available
                  ? '${money(option.oneWayCost)} one-way (sabke liye) • ${option.durationText}'
                  : 'Is doori par available nahi',
              style: TextStyle(
                fontSize: 12,
                color: available ? kMuted : const Color(0xFFB3261E),
                fontWeight: available ? FontWeight.normal : FontWeight.w600,
              ),
            ),
          ),
          children: [
            if (!available) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF0E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '❌ Is route par available nahi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      option.unavailableReason,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF7A4A35),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Upar ke available options me se apna transport chuno — poora kharcha usi se judega.',
                      style: TextStyle(fontSize: 11, color: kMuted),
                    ),
                  ],
                ),
              ),
            ],
            if (available)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: FilledButton.icon(
                    onPressed: isSelected
                        ? null
                        : () => _selectOption(legIndex, index),
                    icon: Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 17,
                    ),
                    label: Text(
                      isSelected
                          ? 'Ye transport chuna gaya hai'
                          : 'Ye transport chuno',
                    ),
                  ),
                ),
              ),
            ...option.steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Icon(Icons.circle, size: 5, color: Colors.black38),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        step,
                        style: const TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (available)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  option.note,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF8A6321),
                    height: 1.35,
                  ),
                ),
              ),
            if (option.links.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Book / dekhne ke liye:',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: option.links
                    .map((link) => _linkChip(context, link))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------- hotel
  Widget _hotelSection(BuildContext context) {
    if (plan.hotelNights == 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: const Row(
          children: [
            Icon(Icons.wb_sunny_rounded, color: kAccent),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Ek din ka trip — hotel ki zaroorat nahi, raat tak wapas.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final stay in plan.hotels)
          if (stay.nights > 0)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.hotel_rounded,
                          color: Color(0xFFB7791F),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${stay.city} — ${money(stay.perNight)} / raat',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              stay.note,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: kMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _kv('Raat', '${stay.nights}'),
                  _kv('Rough total', money(stay.total)),
                  _kv('Area', stay.area),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _linkChip(
                        context,
                        BookingLink(
                          'Google hotels',
                          'https://www.google.com/search?q=${Uri.encodeComponent('hotels in ${stay.city}')}',
                        ),
                      ),
                      _linkChip(
                        context,
                        const BookingLink(
                          'MakeMyTrip',
                          'https://www.makemytrip.com/hotels/',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              key,
              style: const TextStyle(fontSize: 12.5, color: kMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _linkChip(BuildContext context, BookingLink link) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _launch(context, link.url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFE9F2EC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD3E6DD)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              link.label,
              style: const TextStyle(
                fontSize: 11.5,
                color: kBrandDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.open_in_new_rounded, size: 12, color: kBrand),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ budget
  Widget _budgetCard() {
    final adjusted = _adjustedPlan;
    final maxCost = adjusted.costs.fold<double>(1, (m, c) {
      return c.amount > m ? c.amount : m;
    });
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total estimate',
                      style: TextStyle(fontSize: 12, color: kMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      money(adjusted.total),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: kBrandDark,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F2EC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Text(
                      'per person',
                      style: TextStyle(fontSize: 10, color: kMuted),
                    ),
                    Text(
                      money(adjusted.perPerson),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          ...adjusted.costs.map((cost) {
            final fraction = (cost.amount / maxCost).clamp(0.0, 1.0).toDouble();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cost.label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        money(cost.amount),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 5,
                      backgroundColor: kSoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(kBrand),
                    ),
                  ),
                  if (cost.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        cost.note,
                        style: const TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- itinerary
  Widget _itinerary() {
    return Column(
      children: List.generate(plan.itinerary.length, (index) {
        final day = plan.itinerary[index];
        final isLast = index == plan.itinerary.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 34,
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: kBrand,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${day.day}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(child: Container(width: 2, color: kLine)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kLine),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...day.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: Icon(
                                  Icons.circle,
                                  size: 5,
                                  color: kBrand,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ------------------------------------------------------- ghumne + khana
  Widget _exploreSection() {
    final seen = <String>{};
    final stops = <String>[];
    for (final stop in plan.request.stops) {
      if (seen.add(stop.city)) stops.add(stop.city);
    }
    if (stops.isEmpty) return const SizedBox.shrink();
    return Column(children: [for (final city in stops) _exploreCityCard(city)]);
  }

  Widget _exploreCityCard(String city) {
    final info = findCity(city);
    final spots = info?.spots ?? const <String>[];
    final foods = foodsForCity(city);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📍', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(city, style: displayStyle(size: 19, height: 1.15)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '🏛️ GHUMNE KI JAGAHEIN',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: kBrand,
            ),
          ),
          const SizedBox(height: 7),
          if (spots.isEmpty)
            const Text(
              'Is shehar ki famous jagahon ki list jald aayegi.',
              style: TextStyle(fontSize: 12, color: kMuted),
            )
          else
            for (final spot in spots)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _spotLeading(city, spot),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        spot,
                        style: const TextStyle(fontSize: 12.5, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Text(
            '🍽️ FAMOUS KHANA',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: Color(0xFFB7791F),
            ),
          ),
          const SizedBox(height: 8),
          if (foods.isEmpty)
            const Text(
              'Is shehar ke famous khane ki list jald aayegi — neeche Google link se dhoondh sakte ho.',
              style: TextStyle(fontSize: 12, color: kMuted, height: 1.4),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final food in foods)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E0),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      food,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7A5510),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _linkChip(
                context,
                BookingLink(
                  'Jaghein Google par dekho ↗',
                  'https://www.google.com/search?q=${Uri.encodeComponent('best places to visit in $city')}',
                ),
              ),
              _linkChip(
                context,
                BookingLink(
                  'Famous khana dhoondho ↗',
                  'https://www.google.com/search?q=${Uri.encodeComponent('famous food in $city')}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _spotLeading(String city, String spot) {
    final photo = spotPhoto(city, spot);
    if (photo == null) {
      return Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kCream,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.place_rounded, size: 16, color: kAccent),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Image.asset(
        photo,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 52,
          height: 52,
          color: kCream,
          alignment: Alignment.center,
          child: const Icon(Icons.place_rounded, size: 18, color: kAccent),
        ),
      ),
    );
  }

  Widget _tipsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE9F2EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.wb_cloudy_rounded, size: 18, color: kBrand),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    plan.seasonNote,
                    style: const TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...plan.tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 13,
                      color: kBrand,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ misc
  String _mapsUrl() {
    final origin = Uri.encodeComponent(plan.fromCity);
    final dest = Uri.encodeComponent(plan.toCity);
    final cities = plan.request.cities;
    final via = cities.length > 1
        ? '&waypoints=${cities.sublist(0, cities.length - 1).map(Uri.encodeComponent).join('%7C')}'
        : '';
    return 'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$dest$via';
  }

  Future<void> _launch(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('no app');
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Link nahi khul paya — browser me check karein'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _sharePdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('PDF ban raha hai...'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
    try {
      await PdfService.share(_adjustedPlan);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('PDF nahi ban paya, dobara try karein'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _copyPlan(BuildContext context) async {
    final adjusted = _adjustedPlan;
    final buffer = StringBuffer()
      ..writeln('SAFAR — TRIP PLAN')
      ..writeln(plan.routeLabel)
      ..writeln(
        '${plan.request.days} din • ${plan.request.travellers} log • ${plan.request.style.label}',
      )
      ..writeln('Distance: ${plan.distanceKm.round()} km')
      ..writeln()
      ..writeln('KAISE PAHUNCHEIN:');
    for (final leg in adjusted.legs) {
      buffer
        ..writeln('${leg.title} (${leg.distanceKm.round()} km)')
        ..writeln(
          '  ${leg.best.mode} — ${money(leg.best.oneWayCost)} one-way • ${leg.best.durationText}',
        );
      for (final step in leg.best.steps) {
        buffer.writeln('  - $step');
      }
    }
    buffer
      ..writeln()
      ..writeln('HOTEL:');
    for (final stay in plan.hotels) {
      if (stay.nights > 0) {
        buffer.writeln(
          '  ${stay.city}: ${money(stay.perNight)}/raat × ${stay.nights} = ${money(stay.total)}',
        );
      }
    }
    buffer
      ..writeln()
      ..writeln('KHARCHA:');
    for (final cost in adjusted.costs) {
      buffer.writeln('- ${cost.label}: ${money(cost.amount)}');
    }
    buffer
      ..writeln(
        'TOTAL: ${money(adjusted.total)} (per person ${money(adjusted.perPerson)})',
      )
      ..writeln()
      ..writeln('DIN-WISE PLAN:');
    for (final day in plan.itinerary) {
      buffer.writeln('Day ${day.day} — ${day.title}');
      for (final item in day.items) {
        buffer.writeln('  · $item');
      }
    }
    buffer
      ..writeln()
      ..writeln('Note: rates estimate hain, booking se pehle check karein.');

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Plan copy ho gaya — WhatsApp par paste kar sakte hain'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: displayStyle(size: 22, height: 1.15)),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                subtitle,
                style: const TextStyle(fontSize: 11.5, color: kMuted),
              ),
            ),
        ],
      ),
    );
  }
}
