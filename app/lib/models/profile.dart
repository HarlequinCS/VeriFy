import 'package:flutter/material.dart';

/// Built-in pictures, so no photos need to be stored.
const avatars = {
  'shield': (Icons.shield_rounded, Color(0xff0b6fa8)),
  'cat': (Icons.pets_rounded, Color(0xff9a4d00)),
  'rocket': (Icons.rocket_launch_rounded, Color(0xffb0304f)),
  'leaf': (Icons.eco_rounded, Color(0xff27713a)),
  'star': (Icons.star_rounded, Color(0xff8a6100)),
  'music': (Icons.music_note_rounded, Color(0xff7040a8)),
  'book': (Icons.menu_book_rounded, Color(0xff007175)),
  'football': (Icons.sports_soccer_rounded, Color(0xff42526b)),
};

class Profile {
  const Profile({
    this.name,
    this.avatar = 'shield',
    this.quizBest,
    this.reports = 0,
  });

  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
    name: map['name'] as String?,
    avatar: avatars.containsKey(map['avatar'])
        ? map['avatar'] as String
        : 'shield',
    quizBest: (map['quiz_best'] as num?)?.toInt(),
    reports: (map['reports'] as num? ?? 0).toInt(),
  );

  final String? name;
  final String avatar;
  final int? quizBest;
  final int reports;
}
