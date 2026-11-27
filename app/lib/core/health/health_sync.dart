import '../db/app_database.dart';
import 'health_backend.dart';
import 'health_reader.dart';
import 'hk_point.dart';

/// Sync window settings. [ASSUMPTION] values from TECH_SPEC §5.1; not game numbers.
class HealthSyncConfig {
  const HealthSyncConfig({
    this.historyDays = 365,
    this.chunkDays = 30,
    this.batchSize = 1000,
    this.overlap = const Duration(days: 1),
  });

  /// How far back the first import goes (older data only seeds baselines, later).
  final int historyDays;
  final int chunkDays;

  /// Points per upload; the server accepts at most 2000.
  final int batchSize;

  /// Incremental syncs re-read this much before the cursor (late-arriving samples); the server
  /// ignores what it already has.
  final Duration overlap;
}

class SyncProgress {
  const SyncProgress({required this.fraction, required this.summary});
  final double fraction;
  final IngestSummary summary;
}

/// Reads Apple Health and uploads it for server-side verification. The server decides tiers;
/// nothing here assigns trust.
class HealthSyncService {
  HealthSyncService({
    required HealthReader reader,
    required HealthBackend backend,
    required AppDatabase db,
    required String userId,
    DateTime Function()? now,
    this.config = const HealthSyncConfig(),
  }) : _reader = reader,
       _backend = backend,
       _db = db,
       _userId = userId,
       _now = now ?? DateTime.now;

  /// Namespaced by user: a second account on the same phone must not inherit the first one's cursor.
  static String cursorKeyFor(String userId) => 'healthkit.synced_to:$userId';

  final String _userId;
  String get cursorKey => cursorKeyFor(_userId);

  final HealthReader _reader;
  final HealthBackend _backend;
  final AppDatabase _db;
  final DateTime Function() _now;
  final HealthSyncConfig config;

  Future<DateTime?> lastSyncedTo() async {
    final v = await _db.getMeta(cursorKey);
    // Stored as UTC; chunking works on local calendar days, so convert back.
    return v == null ? null : DateTime.tryParse(v)?.toLocal();
  }

  /// First import: [HealthSyncConfig.historyDays] back, oldest chunk first. Resumable: the cursor
  /// moves after every chunk, and re-uploading is harmless (server de-duplicates by external id).
  Stream<SyncProgress> importHistory() async* {
    final now = _now();
    final cursor = await lastSyncedTo();
    final start = cursor ?? now.subtract(Duration(days: config.historyDays));
    yield* _run(start, now);
  }

  /// Everything since the last sync (or a full import when never synced).
  Future<IngestSummary> syncIncremental() async {
    final now = _now();
    final cursor = await lastSyncedTo();
    final start = cursor == null
        ? now.subtract(Duration(days: config.historyDays))
        : cursor.subtract(config.overlap);
    var total = const IngestSummary();
    await for (final p in _run(start, now)) {
      total = p.summary;
    }
    return total;
  }

  Stream<SyncProgress> _run(DateTime start, DateTime end) async* {
    // Chunks are aligned to local midnight so a daily steps bucket is never split across two
    // chunks; only the last chunk ends at `end` (now).
    final first = DateTime(start.year, start.month, start.day);
    final totalMs = end.difference(first).inMilliseconds.clamp(1, 1 << 62);
    var total = const IngestSummary();
    var from = first;
    while (from.isBefore(end)) {
      final next = DateTime(from.year, from.month, from.day + config.chunkDays);
      final to = next.isAfter(end) ? end : next;
      final points = _completedDaysOnly(await _reader.read(from, to), end);
      for (var i = 0; i < points.length; i += config.batchSize) {
        final batch = points.sublist(
          i,
          (i + config.batchSize).clamp(0, points.length),
        );
        total += await _backend.upload(batch);
      }
      await _db.setMeta(cursorKey, to.toUtc().toIso8601String());
      from = to;
      yield SyncProgress(
        fraction: (to.difference(first).inMilliseconds / totalMs).clamp(
          0.0,
          1.0,
        ),
        summary: total,
      );
    }
    // Everything is uploaded: let the server rebuild skills, level and attributes now.
    await _backend.finish();
  }

  /// A daily steps bucket is only final once the day is over; a partial bucket would be stored once
  /// and never updated (the server keeps the first copy of an external id), so hold today back.
  List<HkPoint> _completedDaysOnly(List<HkPoint> points, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return [
      for (final p in points)
        if (p.type != 'STEPS' || !p.dateTo.isAfter(today)) p,
    ];
  }
}
