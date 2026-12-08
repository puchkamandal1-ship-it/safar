import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../format.dart';
import '../models/trip.dart';

class PdfService {
  static String _rs(num value) => money(value).replaceAll('₹', 'Rs. ');

  static Future<void> share(TripPlan plan) async {
    final brand = PdfColor.fromInt(0xFF0F5C4A);
    final soft = PdfColor.fromInt(0xFFF3EDE2);
    final grey = PdfColor.fromInt(0xFF5F6F67);

    final heading = pw.TextStyle(
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
      color: brand,
    );
    final body = pw.TextStyle(fontSize: 9.5, color: PdfColors.black);
    final small = pw.TextStyle(fontSize: 8.5, color: grey);

    pw.Widget section(String title) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: heading),
            pw.SizedBox(height: 3),
            pw.Container(height: 0.8, color: soft),
          ],
        ),
      );
    }

    final doc = pw.Document(title: 'Safar Trip Plan');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 32),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Safar • ${context.pageNumber}/${context.pagesCount}',
            style: small,
          ),
        ),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'SAFAR',
                style: pw.TextStyle(
                  fontSize: 26,
                  fontWeight: pw.FontWeight.bold,
                  color: brand,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text('TRIP PLAN', style: heading),
              ),
              pw.Spacer(),
              pw.Text(
                '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                style: small,
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            plan.routeLabel,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            '${plan.request.days} din  •  ${plan.request.travellers} log  •  '
            '${plan.request.style.label}  •  ${plan.distanceKm.round()} km',
            style: small,
          ),

          // ---------------- transport ----------------
          section('KAISE PAHUNCHEIN'),
          for (final leg in plan.legs) ...[
            pw.Text(
              '${leg.title}  (${leg.distanceKm.round()} km)',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Best: ${leg.best.mode} — ${_rs(leg.best.oneWayCost)} one-way, '
              '${leg.best.durationText}',
              style: body,
            ),
            for (final step in leg.best.steps)
              pw.Bullet(text: step, style: body),
            pw.SizedBox(height: 6),
          ],

          // ---------------- hotel ----------------
          section('HOTEL'),
          if (plan.hotelNights == 0)
            pw.Text(
              'Ek din ka trip — hotel ki zaroorat nahi, raat tak wapas.',
              style: body,
            )
          else
            for (final stay in plan.hotels)
              if (stay.nights > 0)
                pw.Bullet(
                  text:
                      '${stay.city}: ${_rs(stay.perNight)}/raat x ${stay.nights} raat '
                      '= ${_rs(stay.total)} • ${stay.area}',
                  style: body,
                ),

          // ---------------- budget ----------------
          section('KHARCHA'),
          for (final cost in plan.costs)
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    cost.note.isEmpty
                        ? cost.label
                        : '${cost.label}  (${cost.note})',
                    style: body,
                  ),
                ),
                pw.Text(
                  _rs(cost.amount),
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: soft,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  '${_rs(plan.total)}   (per person ${_rs(plan.perPerson)})',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: brand,
                  ),
                ),
              ],
            ),
          ),

          // ---------------- itinerary ----------------
          section('DIN-WISE PLAN'),
          for (final day in plan.itinerary) ...[
            pw.Text(
              'Day ${day.day} — ${day.title}',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            for (final item in day.items) pw.Bullet(text: item, style: body),
            pw.SizedBox(height: 4),
          ],

          // ---------------- tips ----------------
          section('DHYAN RAKHEIN'),
          pw.Text(plan.seasonNote, style: body),
          pw.SizedBox(height: 4),
          for (final tip in plan.tips) pw.Bullet(text: tip, style: body),
          pw.SizedBox(height: 10),
          pw.Text(
            'Note: rates average market rates par estimate hain. Booking se pehle '
            'actual price zaroor check karein.',
            style: small,
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'safar-plan.pdf');
  }
}
