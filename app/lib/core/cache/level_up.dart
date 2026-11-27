import 'dart:convert';

import '../format.dart';
import '../skills_ui.dart';
import 'projection_models.dart';

class Gain {
  const Gain({
    required this.kind,
    required this.id,
    required this.name,
    required this.from,
    required this.to,
  });

  /// 'attr' or 'skill'.
  final String kind;
  final String id;
  final String name;
  final String from;
  final String to;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'id': id,
    'name': name,
    'from': from,
    'to': to,
  };
  factory Gain.fromJson(Map<String, dynamic> j) => Gain(
    kind: j['kind'] as String,
    id: j['id'] as String,
    name: j['name'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
  );
}

class LevelUp {
  const LevelUp({
    required this.from,
    required this.to,
    required this.nextXp,
    required this.gains,
  });
  final int from;
  final int to;
  final double? nextXp;
  final List<Gain> gains;

  String toJsonString() => jsonEncode({
    'from': from,
    'to': to,
    'next_xp': nextXp,
    'gains': [for (final g in gains) g.toJson()],
  });

  factory LevelUp.fromJsonString(String s) {
    final j = (jsonDecode(s) as Map).cast<String, dynamic>();
    return LevelUp(
      from: j['from'] as int,
      to: j['to'] as int,
      nextXp: (j['next_xp'] as num?)?.toDouble(),
      gains: [
        for (final g in (j['gains'] as List))
          Gain.fromJson((g as Map).cast<String, dynamic>()),
      ],
    );
  }
}

/// Decides whether a refresh deserves a level-up moment.
///
/// - Never on the first sync ([acknowledged] is null): the first import is not a "level up".
/// - Only when the level went UP past what the user already saw; a rules change can lower a level.
/// - Gains compare the previous cache with the new one using the same rounding as every other screen.
LevelUp? detectLevelUp({
  required int? acknowledged,
  required ProjectionData? before,
  required ProjectionData after,
}) {
  final now = after.character;
  if (acknowledged == null || now == null || now.level <= acknowledged) {
    return null;
  }

  final attrGains = <(int, Gain)>[];
  final skillGains = <(int, Gain)>[];
  if (before != null) {
    for (final a in attrOrder) {
      final b = before.latest(a);
      final n = after.latest(a);
      if (b == null || n == null) {
        continue;
      }
      final from = displayAttr(b.shown);
      final to = displayAttr(n.shown);
      if (to > from) {
        attrGains.add((
          to - from,
          Gain(kind: 'attr', id: a, name: a, from: '$from', to: '$to'),
        ));
      }
    }
    for (final s in after.skills.values) {
      final b = before.skills[s.skillId];
      if (b != null && s.level > b.level) {
        skillGains.add((
          s.level - b.level,
          Gain(
            kind: 'skill',
            id: s.skillId,
            name: after.skillInfo(s.skillId).name,
            from: 'Lv ${b.level}',
            to: 'Lv ${s.level}',
          ),
        ));
      }
    }
  }
  attrGains.sort((a, b) => b.$1.compareTo(a.$1));
  skillGains.sort((a, b) => b.$1.compareTo(a.$1));

  // Up to three rows: the two biggest attribute moves, then the biggest skill move, then anything left.
  final gains = <Gain>[
    ...attrGains.take(2).map((e) => e.$2),
    ...skillGains.take(1).map((e) => e.$2),
  ];
  for (final e in [...attrGains.skip(2), ...skillGains.skip(1)]) {
    if (gains.length >= 3) {
      break;
    }
    gains.add(e.$2);
  }
  return LevelUp(
    from: acknowledged,
    to: now.level,
    nextXp: now.nextXp,
    gains: gains,
  );
}
