// Unit tests for StatusUtils.determineStatus()
// Run with:  flutter test test/status_utils_test.dart --reporter expanded

import 'package:flutter_test/flutter_test.dart';
import 'package:mooshu_health/utils/status_utils.dart';

void main() {
  // ── Stable ─────────────────────────────────────────────────────────────────
  group('StatusUtils — Stable', () {
    test('all normal vitals → Stable', () {
      expect(
        StatusUtils.determineStatus(
          systolic: 120, diastolic: 80,
          heartRate: 72, oxygenSaturation: 98.0, temperature: 36.8,
        ),
        StatusUtils.stable,
      );
    });

    test('no vitals at all → Stable', () {
      expect(StatusUtils.determineStatus(), StatusUtils.stable);
    });

    test('borderline BP 139 / 89 → Stable (just below threshold)', () {
      expect(
        StatusUtils.determineStatus(systolic: 139, diastolic: 89),
        StatusUtils.stable,
      );
    });

    test('normal heart rate 80 bpm → Stable', () {
      expect(StatusUtils.determineStatus(heartRate: 80), StatusUtils.stable);
    });

    test('SpO2 exactly 95 % → Stable (not below threshold)', () {
      expect(StatusUtils.determineStatus(oxygenSaturation: 95.0), StatusUtils.stable);
    });

    test('temperature 37.9 °C → Stable (just below 38 threshold)', () {
      expect(StatusUtils.determineStatus(temperature: 37.9), StatusUtils.stable);
    });
  });

  // ── Critical ───────────────────────────────────────────────────────────────
  group('StatusUtils — Critical', () {
    test('systolic ≥ 180 → Critical', () {
      expect(StatusUtils.determineStatus(systolic: 180), StatusUtils.critical);
    });

    test('systolic 190 → Critical', () {
      expect(StatusUtils.determineStatus(systolic: 190), StatusUtils.critical);
    });

    test('low systolic < 90 → Critical', () {
      expect(StatusUtils.determineStatus(systolic: 88), StatusUtils.critical);
    });

    test('diastolic ≥ 120 → Critical', () {
      expect(StatusUtils.determineStatus(diastolic: 120), StatusUtils.critical);
    });

    test('heart rate ≥ 130 bpm → Critical', () {
      expect(StatusUtils.determineStatus(heartRate: 130), StatusUtils.critical);
    });

    test('severe bradycardia < 45 bpm → Critical', () {
      expect(StatusUtils.determineStatus(heartRate: 44), StatusUtils.critical);
    });

    test('SpO2 < 90 % → Critical', () {
      expect(StatusUtils.determineStatus(oxygenSaturation: 89.0), StatusUtils.critical);
    });

    test('temperature ≥ 40.0 °C → Critical', () {
      expect(StatusUtils.determineStatus(temperature: 40.0), StatusUtils.critical);
    });

    test('Critical overrides followUpRecommended flag', () {
      expect(
        StatusUtils.determineStatus(systolic: 200, followUpRecommended: true),
        StatusUtils.critical,
      );
    });
  });

  // ── Follow-up ──────────────────────────────────────────────────────────────
  group('StatusUtils — Follow-up', () {
    test('systolic ≥ 140 → Follow-up', () {
      expect(StatusUtils.determineStatus(systolic: 140), StatusUtils.followUp);
    });

    test('diastolic ≥ 90 → Follow-up', () {
      expect(StatusUtils.determineStatus(diastolic: 90), StatusUtils.followUp);
    });

    test('heart rate ≥ 100 bpm → Follow-up', () {
      expect(StatusUtils.determineStatus(heartRate: 100), StatusUtils.followUp);
    });

    test('heart rate < 55 bpm → Follow-up', () {
      expect(StatusUtils.determineStatus(heartRate: 54), StatusUtils.followUp);
    });

    test('SpO2 94.9 % → Follow-up', () {
      expect(StatusUtils.determineStatus(oxygenSaturation: 94.9), StatusUtils.followUp);
    });

    test('temperature 38.0 °C → Follow-up', () {
      expect(StatusUtils.determineStatus(temperature: 38.0), StatusUtils.followUp);
    });

    test('followUpRecommended flag alone → Follow-up', () {
      expect(StatusUtils.determineStatus(followUpRecommended: true), StatusUtils.followUp);
    });

    test('normal vitals + followUpRecommended → Follow-up', () {
      expect(
        StatusUtils.determineStatus(
          systolic: 115, diastolic: 75, heartRate: 68,
          oxygenSaturation: 99.0, temperature: 36.5,
          followUpRecommended: true,
        ),
        StatusUtils.followUp,
      );
    });
  });

  // ── Age-aware thresholds ───────────────────────────────────────────────────
  group('StatusUtils — Age-aware thresholds', () {
    test('age 65: BP 132/88 → Follow-up (elderly BP threshold is 130)', () {
      expect(
        StatusUtils.determineStatus(systolic: 132, diastolic: 88, age: 65),
        StatusUtils.followUp,
      );
    });

    test('age 64: BP 132/88 → Stable (non-elderly threshold is 140)', () {
      expect(
        StatusUtils.determineStatus(systolic: 132, diastolic: 88, age: 64),
        StatusUtils.stable,
      );
    });

    test('age 80+: any vitals → Follow-up regardless of values', () {
      expect(
        StatusUtils.determineStatus(
          systolic: 118, diastolic: 76, heartRate: 70,
          oxygenSaturation: 98.0, temperature: 36.6,
          age: 80,
        ),
        StatusUtils.followUp,
      );
    });

    test('age 80+ with no vitals → Stable (veryElderly rule only applies when vitals are present)', () {
      expect(StatusUtils.determineStatus(age: 80), StatusUtils.stable);
    });

    test('Critical threshold unchanged for elderly', () {
      expect(
        StatusUtils.determineStatus(systolic: 185, age: 70),
        StatusUtils.critical,
      );
    });
  });

  // ── STATUS IS BASED ON MOST RECENT RECORD ONLY ────────────────────────────
  //
  // The server calls determineStatus() on each record individually and stores
  // the result in determinedStatus. When recalculating a patient's overall
  // status, it calls determineStatus() only on the MOST RECENT record.
  //
  // These tests verify that determineStatus() is stateless and pure:
  // the same inputs always produce the same output, and a previous call with
  // critical vitals has zero effect on the result of a later call with stable vitals.
  //
  // Scenario being tested:
  //   Week 1 — patient has crisis: BP 195/125 → Critical
  //   Week 2 — patient recovers:  BP 118/76  → Stable
  //   Expected patient status: Stable (based on the MOST RECENT record)
  //
  group('StatusUtils — most recent record determines status (stateless)', () {
    test('stable vitals return Stable even if critical vitals were evaluated before', () {
      // Simulate "last week's" critical record
      final lastWeek = StatusUtils.determineStatus(
        systolic: 195, diastolic: 125, heartRate: 135,
        oxygenSaturation: 87.0, temperature: 40.2,
      );
      expect(lastWeek, StatusUtils.critical);

      // Simulate "today's" stable record — must return Stable, not Critical
      final today = StatusUtils.determineStatus(
        systolic: 118, diastolic: 76, heartRate: 70,
        oxygenSaturation: 98.0, temperature: 36.7,
      );
      expect(today, StatusUtils.stable);
      expect(today, isNot(StatusUtils.critical));
    });

    test('critical vitals return Critical even if stable vitals were evaluated before', () {
      // A patient was stable before
      final before = StatusUtils.determineStatus(
        systolic: 118, diastolic: 76, heartRate: 70,
      );
      expect(before, StatusUtils.stable);

      // New record shows crisis — must return Critical
      final now = StatusUtils.determineStatus(
        systolic: 200, diastolic: 130,
      );
      expect(now, StatusUtils.critical);
    });

    test('follow-up vitals return Follow-up after a Critical record', () {
      // Previous record: Critical
      final prev = StatusUtils.determineStatus(systolic: 195, diastolic: 125);
      expect(prev, StatusUtils.critical);

      // Most recent record: elevated but not critical
      final latest = StatusUtils.determineStatus(systolic: 148, diastolic: 94);
      expect(latest, StatusUtils.followUp);
      expect(latest, isNot(StatusUtils.critical));
    });

    test('stable vitals return Stable after a Follow-up record', () {
      final prev = StatusUtils.determineStatus(systolic: 148, diastolic: 94,
          followUpRecommended: true);
      expect(prev, StatusUtils.followUp);

      final latest = StatusUtils.determineStatus(systolic: 118, diastolic: 76,
          heartRate: 68, oxygenSaturation: 99.0, temperature: 36.5);
      expect(latest, StatusUtils.stable);
    });

    test('function is deterministic — same inputs always produce same output', () {
      // Calling with identical vitals multiple times must always return the same result
      final result1 = StatusUtils.determineStatus(
          systolic: 120, diastolic: 80, heartRate: 72);
      final result2 = StatusUtils.determineStatus(
          systolic: 120, diastolic: 80, heartRate: 72);
      final result3 = StatusUtils.determineStatus(
          systolic: 120, diastolic: 80, heartRate: 72);

      expect(result1, StatusUtils.stable);
      expect(result1, result2);
      expect(result2, result3);
    });

    test('no carry-over: evaluating 10 critical records then stable still returns Stable', () {
      // Simulate a patient with many historical critical records
      for (int i = 0; i < 10; i++) {
        StatusUtils.determineStatus(systolic: 195, diastolic: 125, heartRate: 135);
      }

      // The most recent (11th) record is stable — status must be Stable
      final mostRecent = StatusUtils.determineStatus(
        systolic: 118, diastolic: 76, heartRate: 70,
        oxygenSaturation: 98.5, temperature: 36.8,
      );
      expect(mostRecent, StatusUtils.stable);
    });
  });

  // ── statusDescription ──────────────────────────────────────────────────────
  group('StatusUtils — statusDescription', () {
    test('Critical returns description containing "Immediate"', () {
      expect(StatusUtils.statusDescription(StatusUtils.critical), contains('Immediate'));
    });

    test('Follow-up returns description containing "Monitoring"', () {
      expect(StatusUtils.statusDescription(StatusUtils.followUp), contains('Monitoring'));
    });

    test('Stable returns description containing "normal"', () {
      expect(StatusUtils.statusDescription(StatusUtils.stable), contains('normal'));
    });

    test('Pending returns description containing "Awaiting"', () {
      expect(StatusUtils.statusDescription(StatusUtils.pending), contains('Awaiting'));
    });
  });
}
