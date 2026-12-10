import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/socs_fact.dart' show BrandLogos;

/// Data yang dicetak di sertifikat.
class CertificateData {
  final String name;
  final String school;
  final String predicate;
  final int totalScore;
  final int roomsCompleted;
  final int roomsTotal;
  final String verificationCode;
  final DateTime date;

  /// Satu baris per ruangan; yang skornya > 0 dianggap sudah dijelajahi dan
  /// namanya dicetak sebagai "bidang yang dijelajahi".
  final List<({String room, int score, int stars})> rows;

  const CertificateData({
    required this.name,
    required this.school,
    required this.predicate,
    required this.totalScore,
    required this.roomsCompleted,
    required this.roomsTotal,
    required this.verificationCode,
    required this.date,
    required this.rows,
  });
}

/// Membuat sertifikat PDF (A4 landscape) sepenuhnya di perangkat.
///
/// Dua halaman (desain Desember 2026):
///
/// 1. **Depan** — latar terang dengan jalur sirkuit tipis di sudut, emblem
///    BINUS samar di tengah, dan bingkai navy; kiri atas logo BINUS + "School
///    of Computer Science / BINUS @Bekasi"; kanan atas pil "CAMPUS ESCAPE
///    [PREDIKAT]"; di tengah judul program, nama peserta (serif), sekolah,
///    kalimat keterangan, chip bidang yang dijelajahi, dan lencana skor; kiri
///    bawah tanggal + penerbit; kanan bawah stempel bulat SoCS; ID verifikasi
///    di tengah bawah.
/// 2. **Belakang** — foto gedung BINUS @Bekasi yang dipudarkan + logo hitam
///    "BINUS UNIVERSITY School of Computer Science" besar di tengah.
///
/// Sengaja TANPA gambar tanda tangan: tanda tangan hanya boleh dicetak kalau
/// ada berkas resmi dari pejabat yang berwenang.
abstract class CertificateService {
  static const _bg = PdfColor.fromInt(0xFFF6F8FB);
  static const _paper = PdfColor.fromInt(0xFFFFFFFF);
  static const _navy = PdfColor.fromInt(0xFF14264D);
  static const _ink = PdfColor.fromInt(0xFF1F2733);
  static const _muted = PdfColor.fromInt(0xFF6B7684);
  static const _blue = PdfColor.fromInt(0xFF0F5FA6);
  static const _orange = PdfColor.fromInt(0xFFF58220);
  static const _amber = PdfColor.fromInt(0xFFF6B93B);
  static const _line = PdfColor.fromInt(0xFFD3DCE8);
  static const _lineSoft = PdfColor.fromInt(0xFFE4EAF2);
  static const _chipFill = PdfColor.fromInt(0xFFEDF1F7);
  static const _chipBorder = PdfColor.fromInt(0xFFC4CEDC);

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// Emblem BINUS (versi bergaris silang, tanpa tulisan) yang sudah dibuat
  /// samar (alpha 9%) untuk latar halaman depan.
  static const _watermarkAsset = 'assets/images/logos/binus_emblem_watermark.png';

  /// Logo hitam "BINUS UNIVERSITY School of Computer Science" (latar
  /// transparan) untuk halaman belakang.
  static const _backLogoAsset = 'assets/images/logos/binus_socs_black.png';

  /// Foto gedung BINUS @Bekasi yang sudah dipudarkan (dicampur putih, paling
  /// pudar di tengah supaya logo tetap bersih). Dibuat dari
  /// `campus_hero_wide.jpg`.
  static const _backPhotoAsset = 'assets/images/gallery/certificate_back_bg.jpg';

  /// Ukuran halaman sertifikat. Dipakai juga oleh pratinjau/cetak supaya
  /// kertasnya ikut landscape (tanpa area putih kosong di bawah sertifikat).
  static PdfPageFormat get pageFormat => PdfPageFormat.a4.landscape;

  static Future<Uint8List> build(CertificateData d) async {
    final logo = await _tryLoad(BrandLogos.binus);
    final watermark = await _tryLoad(_watermarkAsset);
    final backLogo = await _tryLoad(_backLogoAsset);
    final backPhoto = await _tryLoad(_backPhotoAsset);
    final doc = pw.Document(
      title: 'Sertifikat Campus Escape',
      author: 'Campus Escape - SoCS BINUS @Bekasi',
    );
    final regular = pw.Font.helvetica();
    final bold = pw.Font.helveticaBold();
    final serif = pw.Font.timesBold();

    final dateText = '${d.date.day} ${_months[d.date.month - 1]} ${d.date.year}';
    final explored = [for (final r in d.rows) if (r.score > 0) r.room];
    final predicate = d.predicate.toUpperCase();
    // Nama panjang dikecilkan supaya tetap satu baris.
    final nameSize = d.name.length <= 22 ? 40.0 : (d.name.length <= 32 ? 31.0 : 25.0);

    const pageW = 841.89, pageH = 595.28;
    const side = 70.0;
    // Emblem samar: 56% lebar halaman, rasio gambar 980 x 568.
    const wmW = pageW * 0.56, wmH = wmW * 568 / 980;
    const contentW = pageW - side * 2;

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => pw.Stack(
          children: [
            // Latar terang, emblem BINUS samar, lalu jalur sirkuit + bingkai
            pw.Positioned.fill(child: pw.Container(color: _bg)),
            if (watermark != null)
              pw.Positioned(
                left: (pageW - wmW) / 2 + 20,
                top: (pageH - wmH) / 2 - 6,
                child: pw.SizedBox(width: wmW, height: wmH, child: pw.Image(watermark, fit: pw.BoxFit.contain)),
              ),
            pw.Positioned.fill(
              child: pw.CustomPaint(
                painter: (canvas, size) {
                  _paintCircuits(canvas, size);
                  _paintFrame(canvas, size);
                },
              ),
            ),

            // ---- Kiri atas: logo + unit ----
            pw.Positioned(
              left: side,
              top: 52,
              child: pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logo != null)
                    pw.SizedBox(width: 112, height: 66, child: pw.Image(logo, fit: pw.BoxFit.contain))
                  else
                    pw.Text('BINUS UNIVERSITY', style: pw.TextStyle(font: bold, fontSize: 18, color: _navy, letterSpacing: 1)),
                  pw.SizedBox(width: 12),
                  pw.Container(width: 1, height: 42, color: _orange),
                  pw.SizedBox(width: 12),
                  pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('School of', style: pw.TextStyle(font: bold, fontSize: 10, color: _blue)),
                      pw.Text('Computer Science', style: pw.TextStyle(font: bold, fontSize: 10, color: _blue)),
                      pw.SizedBox(height: 2),
                      pw.Text('BINUS @Bekasi', style: pw.TextStyle(font: regular, fontSize: 9, color: _blue)),
                    ],
                  ),
                ],
              ),
            ),

            // ---- Kanan atas: pil program + predikat ----
            pw.Positioned(
              right: side,
              top: 58,
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  // Radius selalu = setengah tinggi (paket `pdf` tidak membatasi
                  // radius; nilai lebih besar membuat bentuknya rusak).
                  pw.Container(
                    height: 26,
                    padding: const pw.EdgeInsets.only(left: 12, right: 4),
                    decoration: pw.BoxDecoration(
                      color: _paper,
                      borderRadius: pw.BorderRadius.circular(13),
                      border: pw.Border.all(color: _navy, width: 1.2),
                    ),
                    child: pw.Row(
                      mainAxisSize: pw.MainAxisSize.min,
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text('CAMPUS ESCAPE', style: pw.TextStyle(font: bold, fontSize: 12, color: _navy, letterSpacing: 0.6)),
                        pw.SizedBox(width: 8),
                        pw.Container(
                          height: 18,
                          padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                          decoration: pw.BoxDecoration(color: _navy, borderRadius: pw.BorderRadius.circular(9)),
                          child: pw.Row(
                            mainAxisSize: pw.MainAxisSize.min,
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Text(predicate, style: pw.TextStyle(font: bold, fontSize: 8.5, color: _amber, letterSpacing: 1)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 7),
                  pw.Text('CERTIFICATE OF ACHIEVEMENT', style: pw.TextStyle(font: regular, fontSize: 9.5, color: _ink, letterSpacing: 1.2)),
                ],
              ),
            ),

            // ---- Tengah ----
            pw.Positioned(
              left: side,
              top: 146,
              child: pw.SizedBox(
                width: contentW,
                child: pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.RichText(
                      textAlign: pw.TextAlign.center,
                      text: pw.TextSpan(
                        style: pw.TextStyle(font: bold, fontSize: 24, letterSpacing: 0.5),
                        children: [
                          pw.TextSpan(text: 'CAMPUS ESCAPE: ', style: pw.TextStyle(font: bold, color: _navy)),
                          pw.TextSpan(text: 'JUNIOR IT EXPLORER', style: pw.TextStyle(font: bold, color: _orange)),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 14),
                    pw.Text('Sertifikat ini diberikan kepada', style: pw.TextStyle(font: regular, fontSize: 10.5, color: _ink)),
                    pw.SizedBox(height: 6),
                    pw.Text(d.name, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: serif, fontSize: nameSize, color: _navy)),
                    if (d.school.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(d.school, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: regular, fontSize: 12, color: _ink)),
                    ],
                    pw.SizedBox(height: 14),
                    pw.SizedBox(
                      width: 500,
                      child: pw.RichText(
                        textAlign: pw.TextAlign.center,
                        text: pw.TextSpan(
                          style: pw.TextStyle(font: regular, fontSize: 10.5, color: _ink, lineSpacing: 2),
                          text: 'telah berhasil menyelesaikan ${d.roomsCompleted} dari ${d.roomsTotal} ruangan dengan predikat ',
                          children: [
                            pw.TextSpan(text: d.predicate, style: pw.TextStyle(font: bold)),
                            pw.TextSpan(
                              style: pw.TextStyle(font: regular),
                              text: ' dalam program edukasi escape room untuk mengenal dunia Computer Science & Software Engineering, '
                                  'diselenggarakan oleh School of Computer Science BINUS University @Bekasi.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 16),

                    // Bidang yang dijelajahi
                    pw.SizedBox(
                      width: 640,
                      child: pw.Wrap(
                        alignment: pw.WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final name in explored) _chip(name, regular),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 16),

                    // Lencana skor
                    pw.SizedBox(
                      width: 196,
                      height: 32,
                      child: pw.Stack(
                        children: [
                          pw.Positioned.fill(
                            child: pw.CustomPaint(painter: (canvas, size) => _paintScoreBadge(canvas, size)),
                          ),
                          pw.Positioned.fill(
                            child: pw.Center(
                              child: pw.RichText(
                                text: pw.TextSpan(
                                  style: pw.TextStyle(font: bold, fontSize: 13),
                                  children: [
                                    pw.TextSpan(text: 'SKOR: ', style: pw.TextStyle(font: bold, color: _navy)),
                                    pw.TextSpan(text: '${d.totalScore} XP', style: pw.TextStyle(font: bold, color: _orange)),
                                  ],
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
            ),

            // ---- Kiri bawah: tanggal + penerbit ----
            pw.Positioned(
              left: side,
              bottom: 58,
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(dateText, style: pw.TextStyle(font: regular, fontSize: 10, color: _ink)),
                  pw.SizedBox(height: 3),
                  pw.Text('School of Computer Science', style: pw.TextStyle(font: bold, fontSize: 10.5, color: _ink)),
                  pw.Text('BINUS University @Bekasi', style: pw.TextStyle(font: regular, fontSize: 9.5, color: _muted)),
                ],
              ),
            ),

            // ---- Tengah bawah: ID verifikasi ----
            pw.Positioned(
              left: side,
              bottom: 40,
              child: pw.SizedBox(
                width: contentW,
                child: pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.RichText(
                      text: pw.TextSpan(
                        style: pw.TextStyle(font: regular, fontSize: 8, color: _muted),
                        text: 'ID verifikasi: ',
                        children: [
                          pw.TextSpan(text: d.verificationCode, style: pw.TextStyle(font: bold, color: _navy, letterSpacing: 0.8)),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 1),
                    pw.Text(
                      'Dibuat otomatis oleh aplikasi Campus Escape. Tunjukkan ID ini di meja registrasi SoCS BINUS @Bekasi untuk verifikasi.',
                      style: pw.TextStyle(font: regular, fontSize: 6.5, color: _muted),
                    ),
                  ],
                ),
              ),
            ),

            // ---- Kanan bawah: stempel ----
            pw.Positioned(right: side, bottom: 52, child: _seal(predicate, bold)),
          ],
        ),
      ),
    );

    // ---- Halaman 2: sisi belakang ----
    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => pw.Stack(
          children: [
            if (backPhoto != null)
              pw.Positioned.fill(child: pw.Image(backPhoto, fit: pw.BoxFit.cover))
            else
              pw.Positioned.fill(child: pw.Container(color: _bg)),
            pw.Positioned.fill(
              child: pw.CustomPaint(painter: (canvas, size) => _paintFrame(canvas, size)),
            ),
            pw.Positioned.fill(
              child: pw.Center(
                child: backLogo != null
                    // Rasio logo 756 x 272.
                    ? pw.SizedBox(width: 470, height: 470 * 272 / 756, child: pw.Image(backLogo, fit: pw.BoxFit.contain))
                    : pw.Column(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: [
                          pw.Text('BINUS UNIVERSITY', style: pw.TextStyle(font: bold, fontSize: 34, color: _ink, letterSpacing: 1)),
                          pw.SizedBox(height: 8),
                          pw.Text('SCHOOL OF COMPUTER SCIENCE', style: pw.TextStyle(font: bold, fontSize: 16, color: _ink, letterSpacing: 2)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  static Future<pw.MemoryImage?> _tryLoad(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      return pw.MemoryImage(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } catch (_) {
      return null;
    }
  }

  /// Chip satu bidang yang dijelajahi.
  static pw.Widget _chip(String name, pw.Font regular) {
    return pw.Container(
      height: 20,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8),
      decoration: pw.BoxDecoration(
        color: _chipFill,
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(color: _chipBorder, width: 0.7),
      ),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(name, style: pw.TextStyle(font: regular, fontSize: 9, color: _ink)),
        ],
      ),
    );
  }

  /// Stempel bulat: cincin ganda + teks melingkar + heksagon dan predikat di
  /// tengah.
  static pw.Widget _seal(String predicate, pw.Font bold) {
    const size = 112.0;
    const r = size / 2;
    const textR = r - 11.5;
    const ringText = 'SCHOOL OF COMPUTER SCIENCE  *  BINUS @BEKASI  *  ';
    final chars = ringText.split('');
    final step = 2 * math.pi / chars.length;

    return pw.SizedBox(
      width: size,
      height: size,
      child: pw.Stack(
        children: [
          pw.Positioned.fill(
            child: pw.CustomPaint(
              painter: (canvas, s) {
                canvas
                  ..setFillColor(_paper)
                  ..drawEllipse(r, r, r, r)
                  ..fillPath()
                  ..setStrokeColor(_navy)
                  ..setLineWidth(1.5)
                  ..drawEllipse(r, r, r - 1, r - 1)
                  ..strokePath()
                  ..setLineWidth(0.7)
                  ..drawEllipse(r, r, r - 4.5, r - 4.5)
                  ..strokePath()
                  ..drawEllipse(r, r, r - 19, r - 19)
                  ..strokePath();

                // Heksagon "kubus" di tengah (koordinat PDF: y ke atas).
                const cx = r, cy = r + 7, hexR = 15.0;
                canvas.setLineWidth(1.1);
                for (var i = 0; i < 6; i++) {
                  final a = math.pi / 2 + i * math.pi / 3;
                  final x = cx + hexR * math.cos(a), y = cy + hexR * math.sin(a);
                  if (i == 0) {
                    canvas.moveTo(x, y);
                  } else {
                    canvas.lineTo(x, y);
                  }
                }
                canvas
                  ..closePath()
                  ..strokePath();
                canvas.setLineWidth(0.9);
                for (final deg in [270.0, 30.0, 150.0]) {
                  final a = deg * math.pi / 180;
                  canvas
                    ..moveTo(cx, cy)
                    ..lineTo(cx + hexR * math.cos(a), cy + hexR * math.sin(a))
                    ..strokePath();
                }
              },
            ),
          ),
          // Teks melingkar: satu huruf per posisi, diputar mengikuti lingkaran.
          for (var i = 0; i < chars.length; i++)
            pw.Positioned(
              left: r + textR * math.cos(-math.pi / 2 + i * step) - 4,
              top: r + textR * math.sin(-math.pi / 2 + i * step) - 4,
              child: pw.SizedBox(
                width: 8,
                height: 8,
                child: pw.Transform.rotate(
                  angle: -(i * step),
                  child: pw.Center(
                    child: pw.Text(chars[i], style: pw.TextStyle(font: bold, fontSize: 5.6, color: _navy)),
                  ),
                ),
              ),
            ),
          // Predikat di bawah heksagon
          pw.Positioned(
            left: 0,
            top: r + 13,
            child: pw.SizedBox(
              width: size,
              child: pw.Text(
                predicate,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: bold, fontSize: 6, color: _navy, letterSpacing: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Lencana skor: segi enam memanjang bergaris navy + dua pasang panah.
  static void _paintScoreBadge(PdfGraphics canvas, PdfPoint size) {
    final w = size.x, h = size.y;
    const cut = 14.0;

    void hexagon(double inset) {
      canvas
        ..moveTo(cut + inset, inset)
        ..lineTo(w - cut - inset, inset)
        ..lineTo(w - inset * 1.3, h / 2)
        ..lineTo(w - cut - inset, h - inset)
        ..lineTo(cut + inset, h - inset)
        ..lineTo(inset * 1.3, h / 2)
        ..closePath();
    }

    canvas.setFillColor(_navy);
    hexagon(0);
    canvas.fillPath();
    canvas.setFillColor(_paper);
    hexagon(2.2);
    canvas.fillPath();

    canvas
      ..setStrokeColor(_chipBorder)
      ..setLineWidth(1.4);
    for (final dx in [0.0, 6.0]) {
      canvas
        ..moveTo(cut + 8 + dx, h / 2 + 5)
        ..lineTo(cut + 3 + dx, h / 2)
        ..lineTo(cut + 8 + dx, h / 2 - 5)
        ..strokePath()
        ..moveTo(w - cut - 8 - dx, h / 2 + 5)
        ..lineTo(w - cut - 3 - dx, h / 2)
        ..lineTo(w - cut - 8 - dx, h / 2 - 5)
        ..strokePath();
    }
  }

  /// Jalur sirkuit tipis di keempat sudut halaman depan. Sengaja hanya di tepi
  /// (di luar area teks) supaya tidak ada garis yang melintasi tulisan.
  static void _paintCircuits(PdfGraphics canvas, PdfPoint size) {
    final w = size.x, h = size.y;

    // Jalur dalam koordinat "dari sudut ke dalam" (dx, dy).
    const traces = [
      [[24.0, 84.0], [44.0, 84.0]],
      [[24.0, 118.0], [48.0, 118.0], [62.0, 132.0], [62.0, 196.0]],
      [[24.0, 160.0], [40.0, 160.0], [52.0, 172.0], [52.0, 240.0]],
      [[120.0, 24.0], [120.0, 38.0], [180.0, 38.0]],
      [[200.0, 24.0], [200.0, 34.0], [250.0, 34.0]],
    ];
    const dust = [[72.0, 210.0], [80.0, 210.0], [80.0, 218.0], [88.0, 218.0], [72.0, 226.0]];

    void corner(bool right, bool top, PdfColor color, bool withDust) {
      double px(double dx) => right ? w - dx : dx;
      double py(double dy) => top ? h - dy : dy;
      canvas
        ..setStrokeColor(color)
        ..setLineWidth(0.8);
      for (final t in traces) {
        canvas.moveTo(px(t.first[0]), py(t.first[1]));
        for (final p in t.skip(1)) {
          canvas.lineTo(px(p[0]), py(p[1]));
        }
        canvas.strokePath();
        // Simpul di ujung jalur
        final ex = px(t.last[0]), ey = py(t.last[1]);
        canvas
          ..setFillColor(_bg)
          ..drawEllipse(ex, ey, 2.4, 2.4)
          ..fillPath()
          ..drawEllipse(ex, ey, 2.4, 2.4)
          ..strokePath();
      }
      if (withDust) {
        canvas.setFillColor(color);
        for (final s in dust) {
          canvas
            ..drawRect(px(s[0]) - 2, py(s[1]) - 2, 4, 4)
            ..fillPath();
        }
      }
    }

    corner(true, true, _line, true);
    corner(false, false, _line, true);
    corner(false, true, _lineSoft, false);
    corner(true, false, _lineSoft, false);
  }

  /// Bingkai navy + garis dalam tipis + kotak kecil di empat sudut (dipakai
  /// di kedua halaman). Latar digambar terpisah di bawahnya.
  static void _paintFrame(PdfGraphics canvas, PdfPoint size) {
    final w = size.x, h = size.y;

    canvas
      ..setStrokeColor(_navy)
      ..setLineWidth(1.3)
      ..drawRect(24, 24, w - 48, h - 48)
      ..strokePath()
      ..setStrokeColor(_line)
      ..setLineWidth(0.6)
      ..drawRect(28.5, 28.5, w - 57, h - 57)
      ..strokePath();

    canvas
      ..setStrokeColor(_navy)
      ..setLineWidth(1);
    for (final c in [
      [24.0, 24.0],
      [w - 24, 24.0],
      [24.0, h - 24],
      [w - 24, h - 24],
    ]) {
      canvas
        ..setFillColor(_paper)
        ..drawRect(c[0] - 2.5, c[1] - 2.5, 5, 5)
        ..fillPath()
        ..drawRect(c[0] - 2.5, c[1] - 2.5, 5, 5)
        ..strokePath();
    }
  }
}
