/// One HealthKit point as uploaded to the `ingest` function (shape: see
/// supabase/functions/_shared/engine/types.ts `HealthKitPoint`). The server alone decides the
/// tier; `recording_method` and `source_id` are only evidence.
class HkPoint {
  const HkPoint({
    required this.uuid,
    required this.type,
    required this.dateFrom,
    required this.dateTo,
    required this.sourceId,
    required this.recordingMethod,
    this.value,
    this.unit,
    this.sourceName,
    this.deviceModel,
    this.workout,
  });

  final String uuid;
  final String type;
  final double? value;
  final String? unit;
  final DateTime dateFrom;
  final DateTime dateTo;
  final String sourceId;
  final String? sourceName;

  /// 'manual' means HKMetadataKeyWasUserEntered == true. Others: automatic, active, unknown.
  final String recordingMethod;
  final String? deviceModel;
  final HkWorkout? workout;

  Map<String, Object?> toJson() => {
    'uuid': uuid,
    'type': type,
    'value': value,
    'unit': unit,
    'date_from': dateFrom.toUtc().toIso8601String(),
    'date_to': dateTo.toUtc().toIso8601String(),
    'source_id': sourceId,
    'source_name': sourceName,
    'recording_method': recordingMethod,
    'device_model': deviceModel,
    'workout': workout?.toJson(),
  };
}

class HkWorkout {
  const HkWorkout({required this.type, this.distanceM, this.energyKcal});

  /// HealthWorkoutActivityType name, e.g. RUNNING (keys of config/workout_map.json).
  final String type;
  final double? distanceM;
  final double? energyKcal;

  Map<String, Object?> toJson() => {
    'type': type,
    'distance_m': distanceM,
    'energy_kcal': energyKcal,
  };
}
