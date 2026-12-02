import 'dart:math';

import 'package:campus_escape/domain/engines/puzzle_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labels = ['kucing', 'anjing', 'burung', 'ikan', 'kelinci', 'bebek'];

  /// [n] kali label yang sama.
  List<String> times(String label, int n) => List.filled(n, label);

  group('AiLabEngine', () {
    test('learned hanya menghitung contoh latih yang dilabeli benar', () {
      final truth = ['kucing', 'kucing', 'anjing', 'ikan'];
      final answers = <String?>['kucing', 'anjing', 'anjing', null];
      final learned = AiLabEngine.learned(labels: labels, truth: truth, answers: answers);
      expect(learned['kucing'], 1);
      expect(learned['anjing'], 1);
      expect(learned['ikan'], 0);
      expect(learned['bebek'], 0);
    });

    test('latihan sempurna dengan jatah 4-4-3-2-1-1 memberi tebakan awal 13/15', () {
      const trainPlan = [4, 4, 3, 2, 1, 1];
      const testPlan = [2, 2, 3, 3, 3, 2];
      final train = [for (var k = 0; k < labels.length; k++) ...times(labels[k], trainPlan[k])];
      final testSet = [for (var k = 0; k < labels.length; k++) ...times(labels[k], testPlan[k])];
      final learned = AiLabEngine.learned(labels: labels, truth: train, answers: train);
      final guesses = AiLabEngine.guesses(labels: labels, learned: learned, testTruth: testSet);
      expect(guesses.length, 15);
      expect(AiLabEngine.correctCount(testSet, guesses), 13);
    });

    test('label dengan 1 contoh: benar, salah, benar', () {
      final learned = {for (final l in labels) l: 0}
        ..['kucing'] = 3
        ..['bebek'] = 1;
      final guesses = AiLabEngine.guesses(labels: labels, learned: learned, testTruth: times('bebek', 3));
      expect(guesses, ['bebek', 'kucing', 'bebek']);
    });

    test('label yang belum dipelajari selalu salah dan jatuh ke label terbanyak', () {
      final learned = {for (final l in labels) l: 0}
        ..['anjing'] = 4
        ..['kucing'] = 2;
      final guesses = AiLabEngine.guesses(labels: labels, learned: learned, testTruth: ['ikan', 'ikan', 'anjing']);
      expect(guesses, ['anjing', 'anjing', 'anjing']);
    });

    test('tebakan salah tidak pernah sama dengan jawaban benar', () {
      final learned = {for (final l in labels) l: 0};
      final guesses = AiLabEngine.guesses(labels: labels, learned: learned, testTruth: labels);
      for (var i = 0; i < labels.length; i++) {
        expect(guesses[i], isNot(labels[i]));
      }
    });
  });

  group('InboxEngine', () {
    test('pick mengambil 2 jebakan + 2 aman tanpa duplikat', () {
      const phishing = ['p1', 'p2', 'p3', 'p4', 'p5'];
      const safe = ['s1', 's2', 's3', 's4', 's5'];
      for (var seed = 0; seed < 20; seed++) {
        final picked = InboxEngine.pick(phishing: phishing, safe: safe, rnd: Random(seed));
        expect(picked.length, 4);
        expect(picked.toSet().length, 4);
        expect(picked.where(phishing.contains).length, 2);
        expect(picked.where(safe.contains).length, 2);
      }
    });

    test('wrongCount menghitung penilaian yang keliru atau kosong', () {
      const truth = [true, false, true, false];
      expect(InboxEngine.wrongCount(isPhishing: truth, verdicts: [true, false, true, false]), 0);
      expect(InboxEngine.wrongCount(isPhishing: truth, verdicts: [false, false, true, true]), 2);
      expect(InboxEngine.wrongCount(isPhishing: truth, verdicts: [true, null, true, false]), 1);
      expect(InboxEngine.wrongCount(isPhishing: truth, verdicts: const []), 4);
    });
  });
}
