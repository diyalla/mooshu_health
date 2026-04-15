import 'package:flutter/material.dart' show Color;

/// Status determination — mirrors server.js determineStatus(). Keep in sync.
///
/// Status values:
///   'Pending'   — patient registered, no medical records yet (grey)
///   'Stable'    — all vitals within normal range (teal/green)
///   'Follow-up' — elevated readings or doctor-flagged (yellow/amber)
///   'Critical'  — life-threatening readings (red)
///
/// Age rules:
///   65–79  → lower BP/SpO₂/temperature follow-up thresholds
///   80+    → always Follow-up after any visit with recorded vitals
class StatusUtils {
  static const String pending  = 'Pending';
  static const String stable   = 'Stable';
  static const String followUp = 'Follow-up';
  static const String critical = 'Critical';

  /// Returns the correct colour for a given status string.
  static Color statusColor(String status) {
    switch (status) {
      case critical:
        return const Color(0xFFE74C3C); // red
      case followUp:
        return const Color(0xFFF39C12); // amber/yellow
      case pending:
        return const Color(0xFF9E9E9E); // grey
      default:
        return const Color(0xFF20A39E); // teal = stable
    }
  }

  /// Determines a patient status from vitals + optional age.
  /// All vitals are nullable — only measured values are passed.
  static String determineStatus({
    int?    systolic,
    int?    diastolic,
    int?    heartRate,
    double? oxygenSaturation,
    double? temperature,
    bool    followUpRecommended = false,
    int?    age,
  }) {
    final bool elderly     = age != null && age >= 65;
    final bool veryElderly = age != null && age >= 80;

    // ── Critical (same thresholds for all ages) ────────────────────────────
    final bool isCritical =
        (systolic         != null && (systolic  >= 180 || systolic  < 90)) ||
        (diastolic        != null &&  diastolic >= 120)                    ||
        (heartRate        != null && (heartRate >= 130 || heartRate < 45)) ||
        (oxygenSaturation != null &&  oxygenSaturation < 90)              ||
        (temperature      != null &&  temperature >= 40.0);

    if (isCritical) return critical;

    // ── Follow-up (lower thresholds for 65+) ──────────────────────────────
    final int    bpSysThreshold = elderly ? 130 : 140;
    final double spo2Threshold  = elderly ? 96  : 95;
    final double tempThreshold  = elderly ? 37.8 : 38.0;

    final bool hasAnyVital =
        systolic != null || diastolic != null || heartRate != null ||
        oxygenSaturation != null || temperature != null;

    final bool needsFollowUp =
        followUpRecommended                                                    ||
        (systolic         != null && systolic  >= bpSysThreshold)             ||
        (diastolic        != null && diastolic >= 90)                         ||
        (heartRate        != null && (heartRate >= 100 || heartRate < 55))    ||
        (oxygenSaturation != null && oxygenSaturation < spo2Threshold)        ||
        (temperature      != null && temperature >= tempThreshold)            ||
        (veryElderly && hasAnyVital); // 80+ always need follow-up after any visit

    if (needsFollowUp) return followUp;

    return stable;
  }

  /// Human-readable description shown below the status badge.
  static String statusDescription(String status) {
    switch (status) {
      case critical:
        return 'Critical — Immediate attention required';
      case followUp:
        return 'Follow-up — Monitoring recommended';
      case pending:
        return 'Pending — Awaiting first medical assessment';
      default:
        return 'Stable — All readings within normal range';
    }
  }
}
