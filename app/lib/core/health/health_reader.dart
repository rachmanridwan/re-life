import 'package:health/health.dart';

import 'hk_point.dart';

/// Reads Apple Health. Abstract so sync logic can be tested without a device.
abstract class HealthReader {
  /// Shows the Apple Health permission sheet. On iOS the result only says the sheet was shown:
  /// Apple never reveals whether READ access was granted (privacy). Use [read] to find out.
  Future<bool> requestAccess();

  Future<List<HkPoint>> read(DateTime from, DateTime to);
}

/// TODO(owner): native Swift channel for HealthKit background delivery, VO2max and workout
/// average heart rate (the `health` package has none of them). See ROADMAP M1 "Deferred to owner".
///
/// Types we read (PRD §5.1 / TECH_SPEC §5.1). Raw heart-rate samples are not read in M1: they are
/// numerous and only needed for intensity (M2). VO2max is not exposed by the `health` package.
const _pointTypes = <HealthDataType>[
  HealthDataType.WORKOUT,
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.MINDFULNESS,
  HealthDataType.RESTING_HEART_RATE,
  HealthDataType.HEART_RATE_VARIABILITY_SDNN,
];
const _stepTypes = <HealthDataType>[HealthDataType.STEPS];
const _allTypes = <HealthDataType>[..._pointTypes, ..._stepTypes];

/// Placeholder source for HealthKit-aggregated step buckets, whose individual source is not
/// reported. It falls under the `com.apple.health.` whitelist prefix. [VERIFY on a device]
const aggregatedStepsSource = 'com.apple.health.aggregate';

/// Stable id of a daily steps bucket: the local calendar date of its midpoint, so re-reading the
/// same day always yields the same id (the server keeps the first copy of an id).
String stepsBucketId(DateTime from, DateTime to) {
  final mid = from.add(to.difference(from) ~/ 2);
  String two(int n) => n.toString().padLeft(2, '0');
  return 'steps:${mid.year}-${two(mid.month)}-${two(mid.day)}';
}

class PackageHealthReader implements HealthReader {
  PackageHealthReader([Health? health]) : _health = health ?? Health();
  final Health _health;
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  Future<bool> requestAccess() async {
    await _configure();
    return _health.requestAuthorization(
      _allTypes,
      permissions: List.filled(_allTypes.length, HealthDataAccess.READ),
    );
  }

  @override
  Future<List<HkPoint>> read(DateTime from, DateTime to) async {
    await _configure();
    final points = <HkPoint>[];

    final raw = await _health.getHealthDataFromTypes(
      types: _pointTypes,
      startTime: from,
      endTime: to,
    );
    for (final p in raw) {
      final mapped = _map(p);
      if (mapped != null) points.add(mapped);
    }

    // Steps: daily buckets computed by HealthKit (it merges phone and watch), aligned to local
    // midnight so the same day always gets the same id. Manually entered steps are excluded; they
    // could only ever be tier C anyway.
    final steps = await _health.getHealthIntervalDataFromTypes(
      startDate: DateTime(from.year, from.month, from.day),
      endDate: to,
      types: _stepTypes,
      interval: 86400,
      recordingMethodsToFilter: const [RecordingMethod.manual],
    );
    for (final p in steps) {
      final v = _numeric(p);
      if (v == null || v <= 0) continue;
      points.add(
        HkPoint(
          uuid: stepsBucketId(p.dateFrom, p.dateTo),
          type: 'STEPS',
          value: v,
          unit: 'COUNT',
          dateFrom: p.dateFrom,
          dateTo: p.dateTo,
          sourceId: p.sourceId.isEmpty ? aggregatedStepsSource : p.sourceId,
          sourceName: p.sourceName,
          recordingMethod: 'automatic',
        ),
      );
    }
    return points;
  }

  HkPoint? _map(HealthDataPoint p) {
    final v = p.value;
    HkWorkout? workout;
    double? number;
    if (v is WorkoutHealthValue) {
      workout = HkWorkout(
        type: v.workoutActivityType.name,
        distanceM: _meters(v.totalDistance, v.totalDistanceUnit),
        energyKcal: v.totalEnergyBurned?.toDouble(),
      );
    } else {
      number = _numeric(p);
    }
    return HkPoint(
      uuid: p.uuid,
      type: p.type.name,
      value: number,
      unit: p.unit.name,
      dateFrom: p.dateFrom,
      dateTo: p.dateTo,
      sourceId: p.sourceId,
      sourceName: p.sourceName,
      recordingMethod: p.recordingMethod.name,
      deviceModel: p.deviceModel,
      workout: workout,
    );
  }

  double? _numeric(HealthDataPoint p) {
    final v = p.value;
    return v is NumericHealthValue ? v.numericValue.toDouble() : null;
  }

  double? _meters(int? distance, HealthDataUnit? unit) {
    if (distance == null) return null;
    final name = unit?.name ?? 'METER';
    if (name.contains('MILE')) return distance * 1609.344;
    if (name.contains('KILOMETER')) return distance * 1000.0;
    return distance.toDouble();
  }
}
