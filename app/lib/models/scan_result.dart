import 'package:flutter/material.dart';

import '../glass.dart';
import '../settings.dart';

enum Verdict {
  scam(
    'Likely scam',
    'Mungkin scam',
    Icons.dangerous,
    Color(0xFFB3261E),
    Color(0xffffa3a3),
  ),
  suspicious(
    'Suspicious',
    'Mencurigakan',
    Icons.warning_amber,
    Color(0xFF8A5000),
    Color(0xffffc67a),
  ),
  noThreats(
    'No threats found',
    'Tiada ancaman ditemui',
    Icons.verified_user,
    Color(0xFF1B6B3A),
    Color(0xff8fe3ac),
  );

  const Verdict(this._en, this._ms, this.icon, this._light, this._dark);

  final String _en;
  final String _ms;
  final IconData icon;
  final Color _light;
  final Color _dark;

  String label(BuildContext context) => context.tr(_en, _ms);
  String get spoken => say(_en, _ms);
  Color color(BuildContext context) => isDark(context) ? _dark : _light;

  // Unknown values are treated with caution, never as safe.
  static Verdict parse(Object? value) => switch (value) {
    'scam' => scam,
    'no_threats' => noThreats,
    _ => suspicious,
  };
}

const _scamTypes = {
  'phishing': ('Phishing', 'Pancingan data'),
  'impersonation': ('Impersonation', 'Penyamaran'),
  'parcel': ('Parcel scam', 'Scam bungkusan'),
  'prize': ('Prize scam', 'Scam hadiah'),
  'job': ('Job scam', 'Scam kerja'),
  'loan': ('Loan scam', 'Scam pinjaman'),
  'investment': ('Investment scam', 'Scam pelaburan'),
  'family_emergency': ('Fake family member', 'Ahli keluarga palsu'),
  'malicious_app': ('Harmful app', 'Aplikasi berbahaya'),
  'other': ('Other', 'Lain-lain'),
};

final scamTypeKeys = _scamTypes.keys.toList();

String scamTypeLabel(BuildContext context, String key) {
  final (english, malay) = _scamTypes[key] ?? _scamTypes['other']!;
  return context.tr(english, malay);
}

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
