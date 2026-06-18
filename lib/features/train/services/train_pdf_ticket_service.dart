import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';

/// IRCTC-style Electronic Reservation Slip (ERS) — clean, no logos, no ads.
class TrainPdfTicketService {
  static const _black    = PdfColors.black;
  static const _white    = PdfColors.white;
  static const _grey     = PdfColor.fromInt(0xFF555555);
  static const _lightBg  = PdfColor.fromInt(0xFFF5F5F5);
  static const _border   = PdfColor.fromInt(0xFFBBBBBB);
  static const _darkBg   = PdfColor.fromInt(0xFF222222);

  static Future<pw.Document> buildDocument(TrainBookingModel b) async {
    final pdf     = pw.Document();
    final regular = pw.Font.helvetica();
    final bold    = pw.Font.helveticaBold();
    final oblique = pw.Font.helveticaOblique();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => _buildPage(b, regular, bold, oblique),
      ),
    );
    return pdf;
  }

  static pw.Widget _buildPage(
    TrainBookingModel b, pw.Font regular, pw.Font bold, pw.Font oblique) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _header(b, bold, regular),
        pw.SizedBox(height: 2),
        _importantNote(regular),
        pw.SizedBox(height: 10),
        _metaGrid(b, bold, regular),
        pw.SizedBox(height: 10),
        _journeyRow(b, bold, regular),
        pw.SizedBox(height: 10),
        _boardingRow(b, bold, regular),
        pw.SizedBox(height: 14),
        _passengerTable(b, bold, regular),
        pw.SizedBox(height: 6),
        _serviceChargeLine(b, regular),
        pw.SizedBox(height: 18),
        _fareSection(b, bold, regular),
        pw.Spacer(),
        _footer(regular, oblique),
      ],
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────────
  static pw.Widget _header(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _black, width: 1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            'Electronic Reservation Slip (ERS)',
            style: pw.TextStyle(font: bold, fontSize: 16, color: _black),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'e-Ticketing Service',
            style: pw.TextStyle(font: regular, fontSize: 10, color: _grey),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('Transaction ID: ${b.bookingId}',
                    style: pw.TextStyle(font: regular, fontSize: 9, color: _grey)),
                pw.SizedBox(height: 3),
                pw.Text('PNR No: ${b.pnr}',
                    style: pw.TextStyle(font: bold, fontSize: 11, color: _black)),
              ]),
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                pw.Text('Class: ${b.selectedFare.classCode}',
                    style: pw.TextStyle(font: regular, fontSize: 9, color: _grey)),
                pw.SizedBox(height: 3),
                pw.Text('Status: ${b.status}',
                    style: pw.TextStyle(font: bold, fontSize: 11, color: _black)),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  // ── IMPORTANT NOTE ─────────────────────────────────────────────────────────
  static pw.Widget _importantNote(pw.Font regular) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border, width: 0.5),
        color: _lightBg,
      ),
      child: pw.Text(
        '• This ticket is valid only along with a valid photo ID in original. '
        'If found travelling without ID proof, passenger will be treated as without ticket '
        'and charged as per extant Railway rules.',
        style: pw.TextStyle(font: regular, fontSize: 8, color: _grey),
      ),
    );
  }

  // ── META GRID (Train, Date, Distance, Booking Date) ────────────────────────
  static pw.Widget _metaGrid(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1.5),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _lightBg),
          children: [
            _cell('Train No. & Name', '${b.train.number} / ${b.train.name}', bold, regular),
            _cell('Date of Journey', _fmtDate(b.query.travelDate), bold, regular),
            _cell('Class', '${b.selectedFare.classCode}  (${_classLabel(b.selectedFare.classCode)})', bold, regular),
            _cell('Quota', 'GENERAL', bold, regular),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('Date of Booking', _fmtDateTime(b.bookingDate), bold, regular),
            _cell('Passengers', '${b.travellers.length}', bold, regular),
            _cell('Booking ID', b.bookingId, bold, regular),
            _cell('Total Fare', 'Rs ${b.totalAmount.toStringAsFixed(0)}', bold, regular),
          ],
        ),
      ],
    );
  }

  // ── JOURNEY ROW (From → To) ────────────────────────────────────────────────
  static pw.Widget _journeyRow(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(1),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _lightBg),
          children: [
            _cell('From', b.train.fromStation, bold, regular),
            _cell('To', b.train.toStation, bold, regular),
            _cell('Departure', b.train.departureTime, bold, regular),
            _cell('Arrival', b.train.arrivalTime, bold, regular),
          ],
        ),
      ],
    );
  }

  // ── BOARDING ROW ───────────────────────────────────────────────────────────
  static pw.Widget _boardingRow(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(1),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          children: [
            _cell('Boarding Station', b.boardingStation, bold, regular),
            _cell('Resv. Upto', b.train.toStation, bold, regular),
            _cell('Scheduled Departure', '${b.train.departureTime}  (${_fmtDate(b.query.travelDate)})', bold, regular),
          ],
        ),
      ],
    );
  }

  // ── PASSENGER TABLE ────────────────────────────────────────────────────────
  static pw.Widget _passengerTable(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    final assignments = _seatAssignments(b.travellers.length, b.selectedFare.classCode);
    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FixedColumnWidth(24),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FixedColumnWidth(30),
        3: const pw.FixedColumnWidth(40),
        4: const pw.FlexColumnWidth(2),
        5: const pw.FlexColumnWidth(2),
        6: const pw.FlexColumnWidth(2),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _lightBg),
          children: [
            _thCell('S.No',   bold),
            _thCell('Name',   bold),
            _thCell('Age',    bold),
            _thCell('Sex',    bold),
            _thCell('Booking Status', bold),
            _thCell('Coach',  bold),
            _thCell('Seat / Berth', bold),
          ],
        ),
        // Passenger rows
        ...b.travellers.asMap().entries.map((e) {
          final seat = assignments[e.key];
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: e.key % 2 == 0 ? _white : _lightBg,
            ),
            children: [
              _tdCell('${e.key + 1}',       regular, center: true),
              _tdCell(e.value.name,         bold),
              _tdCell('${e.value.age}',     regular, center: true),
              _tdCell(e.value.genderLabel,  regular),
              _tdCell('CONFIRM',            bold),
              _tdCell(seat.coach,           regular, center: true),
              _tdCell(seat.seat,            regular, center: true),
            ],
          );
        }),
      ],
    );
  }

  // ── SERVICE CHARGE LINE ────────────────────────────────────────────────────
  static pw.Widget _serviceChargeLine(TrainBookingModel b, pw.Font regular) {
    return pw.Text(
      '■  Service Charge: Rs 0.00 per passenger',
      style: pw.TextStyle(font: regular, fontSize: 8, color: _grey),
    );
  }

  // ── FARE SECTION ───────────────────────────────────────────────────────────
  static pw.Widget _fareSection(TrainBookingModel b, pw.Font bold, pw.Font regular) {
    final f = b.selectedFare;
    final n = b.travellers.length;

    final fareRows = <List<String>>[
      ['Base Fare  (${f.classCode} × $n)',          'Rs ${(f.baseFare * n).toStringAsFixed(0)}'],
      if (f.cateringCharge > 0)    ['Catering',     'Rs ${(f.cateringCharge * n).toStringAsFixed(0)}'],
      if (f.reservationCharge > 0) ['Reservation',  'Rs ${(f.reservationCharge * n).toStringAsFixed(0)}'],
      if (f.superfastCharge > 0)   ['Superfast',    'Rs ${(f.superfastCharge * n).toStringAsFixed(0)}'],
      if (f.tax > 0)               ['Tax',          'Rs ${(f.tax * n).toStringAsFixed(0)}'],
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('FARE DETAILS',
            style: pw.TextStyle(font: bold, fontSize: 9, letterSpacing: 1.5)),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: _border, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
          },
          children: [
            ...fareRows.map((row) => pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: pw.Text(row[0],
                      style: pw.TextStyle(font: regular, fontSize: 9, color: _grey)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: pw.Text(row[1],
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(font: regular, fontSize: 9, color: _black)),
                ),
              ],
            )),
            // Total row
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _darkBg),
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  child: pw.Text('Total Amount Paid',
                      style: pw.TextStyle(font: bold, fontSize: 10, color: _white)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  child: pw.Text('Rs ${b.totalAmount.toStringAsFixed(0)}',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(font: bold, fontSize: 11, color: _white)),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ── FOOTER ─────────────────────────────────────────────────────────────────
  static pw.Widget _footer(pw.Font regular, pw.Font oblique) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(height: 0.5, color: _border),
        pw.SizedBox(height: 8),
        pw.Text(
          'Important: Passengers are required to carry a valid photo ID (Voter ID / Passport / PAN Card / '
          'Driving License / Photo ID issued by Central or State Govt.) in original during the journey.',
          style: pw.TextStyle(font: regular, fontSize: 7, color: _grey),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'This is a computer-generated ticket. No signature required. '
          'For enquiries dial 139 or SMS "RAIL" to 139.',
          style: pw.TextStyle(font: oblique, fontSize: 7, color: _grey),
        ),
      ],
    );
  }

  // ── CELL HELPERS ───────────────────────────────────────────────────────────
  static pw.Widget _cell(
      String label, String value, pw.Font bold, pw.Font regular) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style: pw.TextStyle(font: regular, fontSize: 7,
                  color: _grey, letterSpacing: 0.5)),
          pw.SizedBox(height: 2),
          pw.Text(value,
              style: pw.TextStyle(font: bold, fontSize: 9, color: _black)),
        ],
      ),
    );
  }

  static pw.Widget _thCell(String text, pw.Font bold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(text,
          style: pw.TextStyle(font: bold, fontSize: 8, color: _black)),
    );
  }

  static pw.Widget _tdCell(String text, pw.Font font,
      {bool center = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: pw.Text(text,
          textAlign: center ? pw.TextAlign.center : pw.TextAlign.left,
          style: pw.TextStyle(font: font, fontSize: 9, color: _black)),
    );
  }

  // ── DATE HELPERS ───────────────────────────────────────────────────────────
  static String _fmtDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
               'Jul','Aug','Sep','Oct','Nov','Dec'];
    const w = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${d.day}-${m[d.month - 1]}-${d.year} (${w[d.weekday - 1]})';
  }

  static String _fmtDateTime(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
               'Jul','Aug','Sep','Oct','Nov','Dec'];
    final h  = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '${d.day}-${m[d.month - 1]}-${d.year} $h:$mi';
  }

  static String _classLabel(String c) {
    switch (c) {
      case '1A': return 'AC First Class';
      case '2A': return 'AC 2 Tier';
      case '3A': return 'AC 3 Tier';
      case '3E': return 'AC 3 Tier Economy';
      case 'CC': return 'AC Chair Car';
      case 'SL': return 'Sleeper Class';
      case '2S': return 'Second Sitting';
      default:   return c;
    }
  }
}

// ── Seat helpers ──────────────────────────────────────────────────────────────
class _SeatAssignment {
  const _SeatAssignment({required this.coach, required this.seat});
  final String coach, seat;
}

List<_SeatAssignment> _seatAssignments(int count, String classCode) {
  const pool = ['43 SL','25 UB','31 LB','36 MB','39 UB','44 SL','48 LB','52 UB'];
  final coach = _coachCode(classCode);
  return List.generate(count,
      (i) => _SeatAssignment(coach: coach, seat: pool[i % pool.length]));
}

String _coachCode(String c) {
  switch (c) {
    case '1A':            return 'H1';
    case '2A':            return 'A1';
    case '3A': case '3E': return 'B2';
    case 'CC':            return 'C1';
    case 'SL':            return 'S3';
    case '2S':            return 'D2';
    default:              return 'B2';
  }
}