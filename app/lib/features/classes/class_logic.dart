import '../../core/cache/projection_models.dart';

/// A class from the catalog, with its family.
class ClassDefn {
  const ClassDefn({
    required this.id,
    required this.name,
    required this.familyId,
    required this.familyName,
    required this.skill,
    required this.attrs,
  });
  final String id;
  final String name;
  final String familyId;
  final String familyName;

  /// Specialization skill of a ranked class; null for Hybrid and Rare.
  final String? skill;

  /// The family's attributes (Body: STR, AGI, VIT).
  final List<String> attrs;
}

class RankReq {
  const RankReq(this.name, this.skillLevel, this.attrMin, this.wilMin);
  final String name;
  final int skillLevel;
  final num? attrMin;
  final num? wilMin;
}

/// One line of the build planner: what a requirement needs, what you have, and whether it is met.
class Gap {
  const Gap(this.label, this.have, this.need, {this.suffix = ''});
  final String label;
  final num have;
  final num need;
  final String suffix;
  bool get met => have >= need;
}

class RankPlan {
  const RankPlan({
    required this.current,
    required this.next,
    required this.gaps,
    required this.maxed,
    this.wake = const [],
  });

  /// For a dormant class: what must hold again to wake it (the current rank's attribute and Willpower
  /// requirements), shown before anything about the next rank.
  final List<Gap> wake;

  /// Name of the rank held now (null when none, or for Hybrid and Rare).
  final String? current;

  /// What the next step is called ("Rookie" for a class not earned yet; "Held" for a Hybrid).
  final String? next;
  final List<Gap> gaps;
  final bool maxed;
  int get missing => gaps.where((g) => !g.met).length;
}

List<ClassDefn> classCatalog(ProjectionData d) => [
  for (final f in (d.onboarding?.classes?['families'] as List? ?? const []))
    for (final c in ((f as Map)['classes'] as List))
      ClassDefn(
        id: (c as Map)['id'] as String,
        name: c['name'] as String,
        familyId: f['id'] as String,
        familyName: f['name'] as String,
        skill: c['skill'] as String?,
        attrs: [for (final a in (f['attrs'] as List)) a as String],
      ),
];

List<RankReq> rankReqs(ProjectionData d) => [
  for (final r in (d.rules['classes']?['ranks'] as List? ?? const []))
    RankReq(
      (r as Map)['name'] as String,
      (r['skill_level'] as num).toInt(),
      r['attr_min'] as num?,
      r['wil_min'] as num?,
    ),
];

/// A family's value: its strongest attribute (rules.classes.family_value = max).
double familyValue(ProjectionData d, List<String> attrs) {
  var best = 0.0;
  for (final a in attrs) {
    final v = d.latest(a)?.shown ?? 0;
    if (v > best) best = v;
  }
  return best;
}

ClassInfo? stateOf(ProjectionData d, String classId) {
  for (final c in d.classes) {
    if (c.classId == classId) return c;
  }
  return null;
}

/// The class shown as the main one: the person's pick if it is earned and awake, else the best awake class.
String? mainClassId(ProjectionData d) {
  final awake = d.classes.where((c) => c.awake).toList();
  final pick = d.onboarding?.mainClassId;
  if (pick != null && awake.any((c) => c.classId == pick)) return pick;
  if (awake.isEmpty) return null;
  awake.sort((a, b) {
    final r = b.rank.compareTo(a.rank);
    if (r != 0) return r;
    final h = (a.heldSince ?? '').compareTo(b.heldSince ?? '');
    return h != 0 ? h : a.classId.compareTo(b.classId);
  });
  return awake.first.classId;
}

/// What the next step of a class asks for, against what you have today.
RankPlan planFor(ProjectionData d, ClassDefn c) {
  final st = stateOf(d, c.id);
  final rank = st?.rank ?? 0;
  if (c.skill == null) {
    final cr = d.rules['classes'] as Map? ?? const {};
    if (c.id == 'main_character') {
      final min = (cr['rare']?['all_min'] as num?) ?? 50;
      final spread = (cr['rare']?['max_spread'] as num?) ?? 10;
      final vals = [
        for (final a in const ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'])
          d.latest(a)?.shown ?? 0,
      ];
      final lo = vals.reduce((a, b) => a < b ? a : b);
      final hi = vals.reduce((a, b) => a > b ? a : b);
      return RankPlan(
        current: rank > 0 ? 'Held' : null,
        next: rank > 0 ? null : 'Held',
        maxed: rank > 0,
        gaps: [
          Gap('Weakest attribute', lo.round(), min),
          Gap(
            'Gap between best and weakest (at most $spread)',
            spread - (hi - lo).round(),
            0,
          ),
        ],
      );
    }
    final pair = ((cr['hybrid']?['pairs'] as Map?)?[c.id] as List?) ?? const [];
    final famMin = (cr['hybrid']?['family_min'] as num?) ?? 60;
    final fams = classCatalog(d);
    final gaps = [
      for (final f in pair)
        Gap(
          '${fams.firstWhere((x) => x.familyId == f, orElse: () => c).familyName} family',
          familyValue(
            d,
            fams.firstWhere((x) => x.familyId == f, orElse: () => c).attrs,
          ).round(),
          famMin,
        ),
    ];
    return RankPlan(
      current: rank > 0 ? 'Held' : null,
      next: rank > 0 ? null : 'Held',
      maxed: rank > 0,
      gaps: gaps,
      wake: st?.dormant ?? false ? gaps : const [],
    );
  }
  final reqs = rankReqs(d);
  final skillLevel = d.skills[c.skill]?.level ?? 1;
  final fam = familyValue(d, c.attrs);
  final wil = d.latest('WIL')?.shown ?? 0;
  final current = rank > 0 && rank <= reqs.length ? reqs[rank - 1].name : null;
  // What woke or would wake a dormant class: the CURRENT rank's attribute and Willpower requirement.
  final wake = <Gap>[];
  if ((st?.dormant ?? false) && rank > 0 && rank <= reqs.length) {
    final cur = reqs[rank - 1];
    if (cur.attrMin != null) {
      wake.add(Gap('${c.familyName} attribute', fam.round(), cur.attrMin!));
    }
    if (cur.wilMin != null)
      wake.add(Gap('Willpower', wil.round(), cur.wilMin!));
  }
  if (rank >= reqs.length) {
    return RankPlan(
      current: current,
      next: null,
      gaps: const [],
      maxed: true,
      wake: wake,
    );
  }
  final r = reqs[rank];
  return RankPlan(
    current: current,
    next: r.name,
    maxed: false,
    wake: wake,
    gaps: [
      Gap('${d.skillInfo(c.skill!).name} level', skillLevel, r.skillLevel),
      if (r.attrMin != null)
        Gap('${c.familyName} attribute', fam.round(), r.attrMin!),
      if (r.wilMin != null) Gap('Willpower', wil.round(), r.wilMin!),
    ],
  );
}

String rankName(ProjectionData d, ClassInfo s) {
  if (s.kind != 'ranked') return s.rank > 0 ? 'Held' : 'Not earned';
  final reqs = rankReqs(d);
  return s.rank > 0 && s.rank <= reqs.length
      ? reqs[s.rank - 1].name
      : 'Not earned';
}
