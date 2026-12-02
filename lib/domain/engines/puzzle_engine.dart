// Logic puzzle murni (tanpa Flutter) supaya gampang di-unit-test.

import 'dart:math';

/// Hasil evaluasi satu ruangan.
class PuzzleResult {
  final bool isSuccess;
  final int score;
  final int stars;
  final String feedback;

  const PuzzleResult({
    required this.isSuccess,
    required this.score,
    required this.stars,
    required this.feedback,
  });
}

/// Skor ruangan: base − penalti petunjuk − penalti jawaban salah.
/// Tidak ada bonus waktu: escape room ini santai, tanpa countdown.
abstract class ScoreCalculator {
  static const baseScore = 100;
  static const hintPenalty = 25;
  static const wrongAttemptPenalty = 10;

  static int score({
    required int hintsUsed,
    required int wrongAttempts,
    int base = baseScore,
  }) {
    final penalty = hintsUsed * hintPenalty + wrongAttempts * wrongAttemptPenalty;
    return (base - penalty).clamp(base ~/ 2, base);
  }

  static int stars({required int hintsUsed, required int wrongAttempts}) {
    if (hintsUsed == 0 && wrongAttempts <= 1) return 3;
    if (hintsUsed <= 1 && wrongAttempts <= 3) return 2;
    return 1;
  }

  static PuzzleResult success({
    required int hintsUsed,
    required int wrongAttempts,
    required String feedback,
    int base = baseScore,
  }) =>
      PuzzleResult(
        isSuccess: true,
        score: score(hintsUsed: hintsUsed, wrongAttempts: wrongAttempts, base: base),
        stars: stars(hintsUsed: hintsUsed, wrongAttempts: wrongAttempts),
        feedback: feedback,
      );
}

/// Caesar cipher — Ruang 10 (Cyber Security).
abstract class CipherEngine {
  static String shift(String text, int shift) {
    final buffer = StringBuffer();
    for (final rune in text.toUpperCase().runes) {
      if (rune >= 65 && rune <= 90) {
        final moved = ((rune - 65 + shift) % 26 + 26) % 26;
        buffer.writeCharCode(65 + moved);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Decode = geser balik.
  static String decode(String cipherText, int shift) => CipherEngine.shift(cipherText, -shift);
}

/// Ruang 9 (AI & ML) — "AI" sederhana yang belajar dari label pemain.
///
/// Generik terhadap tipe label [T] (di app: enum hewan) supaya bisa diuji
/// tanpa widget.
abstract class AiLabEngine {
  /// Berapa contoh tiap label yang dipelajari AI: hanya contoh latih yang
  /// dilabeli BENAR oleh pemain yang dihitung.
  static Map<T, int> learned<T>({
    required List<T> labels,
    required List<T> truth,
    required List<T?> answers,
  }) {
    final counts = {for (final l in labels) l: 0};
    for (var i = 0; i < truth.length; i++) {
      if (i < answers.length && answers[i] == truth[i]) {
        counts[truth[i]] = (counts[truth[i]] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Tebakan AI untuk tiap contoh uji, berdasarkan [learned]:
  /// - label yang dipelajari dari ≥ 2 contoh → selalu benar;
  /// - hanya 1 contoh → masih ragu: benar di kemunculan ke-1, ke-3, …,
  ///   salah di kemunculan ke-2, ke-4, …;
  /// - 0 contoh → selalu salah.
  /// Saat salah, AI menebak label lain yang paling banyak ia pelajari
  /// (kalau seri: yang lebih dulu di [labels]).
  static List<T> guesses<T>({
    required List<T> labels,
    required Map<T, int> learned,
    required List<T> testTruth,
  }) {
    T fallbackFor(T truth) {
      T? best;
      for (final l in labels) {
        if (l == truth) continue;
        if (best == null || (learned[l] ?? 0) > (learned[best] ?? 0)) best = l;
      }
      return best ?? truth;
    }

    final seen = <T, int>{};
    final result = <T>[];
    for (final truth in testTruth) {
      final n = seen[truth] ?? 0;
      seen[truth] = n + 1;
      final known = learned[truth] ?? 0;
      final right = known >= 2 || (known == 1 && n.isEven);
      result.add(right ? truth : fallbackFor(truth));
    }
    return result;
  }

  /// Jumlah jawaban yang cocok dengan kunci.
  static int correctCount<T>(List<T> truth, List<T?> answers) {
    var c = 0;
    for (var i = 0; i < truth.length; i++) {
      if (i < answers.length && answers[i] == truth[i]) c++;
    }
    return c;
  }
}

/// Ruang 10 (Cyber Security) tahap 3 — "Tangkap pesan jebakan".
abstract class InboxEngine {
  /// Ambil [perKind] pesan jebakan + [perKind] pesan aman secara acak, lalu
  /// acak urutannya.
  static List<T> pick<T>({
    required List<T> phishing,
    required List<T> safe,
    required Random rnd,
    int perKind = 2,
  }) {
    final a = [...phishing]..shuffle(rnd);
    final b = [...safe]..shuffle(rnd);
    return [...a.take(perKind), ...b.take(perKind)]..shuffle(rnd);
  }

  /// Berapa pesan yang dinilai salah. [verdicts]: true = jebakan,
  /// false = aman, null = belum dinilai (dihitung salah).
  static int wrongCount({required List<bool> isPhishing, required List<bool?> verdicts}) {
    var wrong = 0;
    for (var i = 0; i < isPhishing.length; i++) {
      if (i >= verdicts.length || verdicts[i] != isPhishing[i]) wrong++;
    }
    return wrong;
  }
}
