import 'package:flutter/material.dart';

enum Verdict {
  scam('Likely scam', Icons.dangerous, Color(0xFFB3261E)),
  suspicious('Suspicious', Icons.warning_amber, Color(0xFF8A5000)),
  noThreats('No threats found', Icons.verified_user, Color(0xFF1B6B3A));

  const Verdict(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  // Unknown values are treated with caution, never as safe.
  static Verdict parse(Object? value) => switch (value) {
    'scam' => scam,
    'no_threats' => noThreats,
    _ => suspicious,
  };
}

const scamTypes = {
  'phishing': 'Phishing',
  'impersonation': 'Impersonation',
  'parcel': 'Parcel scam',
  'prize': 'Prize scam',
  'job': 'Job scam',
  'loan': 'Loan scam',
  'investment': 'Investment scam',
  'family_emergency': 'Fake family member',
  'malicious_app': 'Harmful app',
  'other': 'Other',
};

class ScanResult {
  const ScanResult({
    required this.content,
    required this.verdict,
    required this.score,
    this.id,
    this.scamType = 'none',
    this.reasons = const [],
    this.advice = const [],
    this.unavailable = const [],
    this.saved = true,
    this.createdAt,
  });

  factory ScanResult.fromMap(
    Map<String, dynamic> map, {
    String? id,
    DateTime? createdAt,
  }) {
    List<String> strings(String key) =>
        (map[key] as List? ?? const []).whereType<String>().toList();
    return ScanResult(
      id: id ?? map['id'] as String?,
      content: map['content'] as String? ?? '',
      verdict: Verdict.parse(map['verdict']),
      score: (map['score'] as num? ?? 0).toInt(),
      scamType: map['scam_type'] as String? ?? 'none',
      reasons: strings('reasons'),
      advice: strings('advice'),
      unavailable: strings('unavailable'),
      saved: map['saved'] as bool? ?? true,
      createdAt: createdAt,
    );
  }

  final String? id;
  final String content;
  final Verdict verdict;
  final int score;
  final String scamType;
  final List<String> reasons;
  final List<String> advice;
  final List<String> unavailable;
  final bool saved;
  final DateTime? createdAt;
}
