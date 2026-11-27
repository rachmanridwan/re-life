import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/db/app_database.dart';
import 'package:relife/core/health/health_backend.dart';
import 'package:relife/core/health/health_providers.dart';
import 'package:relife/core/health/health_reader.dart';
import 'package:relife/core/health/health_sync.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  final now = DateTime(2026, 11, 27, 15, 30);
  HealthSyncService service(
    FakeReader r,
    FakeHealthBackend b, {
    HealthSyncConfig? config,
  }) => HealthSyncService(
    reader: r,
    backend: b,
    db: db,
    userId: 'u1',
    now: () => now,
    config: config ?? const HealthSyncConfig(),
  );

  test(
    'first import covers 365 days in midnight-aligned chunks and ends at now',
    () async {
      final reader = FakeReader((_, _) => const []);
      final progress = await service(
        reader,
        FakeHealthBackend(),
      ).importHistory().toList();

      final first = reader.reads.first;
      expect(
        first.$1,
        DateTime(2025, 11, 27),
      ); // 365 days back, floored to local midnight
      for (var i = 1; i < reader.reads.length; i++) {
        expect(
          reader.reads[i].$1,
          reader.reads[i - 1].$2,
          reason: 'chunks are contiguous',
        );
      }
      for (final r in reader.reads.sublist(0, reader.reads.length - 1)) {
        expect(
          r.$2,
          DateTime(r.$2.year, r.$2.month, r.$2.day),
          reason: 'chunk ends at local midnight',
        );
      }
      expect(reader.reads.last.$2, now);
      expect(progress.last.fraction, 1.0);
      expect(
        progress.map((p) => p.fraction),
        orderedEquals([...progress.map((p) => p.fraction)]..sort()),
      );
    },
  );

  test('points are uploaded in batches no larger than batchSize', () async {
    final points = [
      for (var i = 0; i < 7; i++) workout('w$i', DateTime(2026, 11, 10, 6 + i)),
    ];
    var served = false;
    final reader = FakeReader((from, to) {
      if (served) return const [];
      served = true;
      return points;
    });
    final backend = FakeHealthBackend();
    final svc = service(
      reader,
      backend,
      config: const HealthSyncConfig(
        historyDays: 30,
        chunkDays: 30,
        batchSize: 3,
      ),
    );
    final out = await svc.importHistory().toList();
    expect(backend.uploads.map((b) => b.length), [3, 3, 1]);
    expect(out.last.summary.stored, 7);
  });

  test(
    'today\'s partial steps bucket is held back; completed days are uploaded',
    () async {
      final yesterday = DateTime(2026, 11, 26);
      final today = DateTime(2026, 11, 27);
      final reader = FakeReader(
        (from, to) => [stepsDay(yesterday), stepsDay(today, steps: 3000)],
      );
      final backend = FakeHealthBackend();
      await service(
        reader,
        backend,
        config: const HealthSyncConfig(historyDays: 2, chunkDays: 30),
      ).importHistory().toList();
      final ids = backend.uploads.expand((b) => b).map((p) => p.uuid).toList();
      expect(ids, ['steps:2026-11-26']);
    },
  );

  test(
    'cursor advances per chunk and a failed import resumes from it',
    () async {
      final reader = FakeReader(
        (from, to) => [
          workout(
            'w-${from.toIso8601String()}',
            from.add(const Duration(hours: 6)),
          ),
        ],
      );
      final backend = FakeHealthBackend()
        ..failUploadAt = 2; // third chunk fails
      final cfg = const HealthSyncConfig(historyDays: 120, chunkDays: 30);
      await expectLater(
        service(reader, backend, config: cfg).importHistory().toList(),
        throwsA(isA<IngestFailure>()),
      );

      final cursor = await service(reader, backend, config: cfg).lastSyncedTo();
      expect(
        cursor,
        DateTime(2026, 7, 30 + 60),
      ); // start (now - 120 days, at midnight) + two 30-day chunks
      final readsBefore = reader.reads.length;

      backend.failUploadAt = null;
      await service(reader, backend, config: cfg).importHistory().toList();
      expect(
        reader.reads[readsBefore].$1,
        DateTime(cursor!.year, cursor.month, cursor.day),
        reason: 'resumes at the cursor, not at the start',
      );
    },
  );

  test(
    'incremental sync re-reads only the overlap before the cursor',
    () async {
      await db.setMeta(
        HealthSyncService.cursorKeyFor('u1'),
        DateTime(2026, 11, 27, 9).toUtc().toIso8601String(),
      );
      final reader = FakeReader((_, _) => const []);
      await service(reader, FakeHealthBackend()).syncIncremental();
      expect(
        reader.reads.first.$1,
        DateTime(2026, 11, 26),
      ); // cursor - 1 day, floored to midnight
      expect(reader.reads.length, 1);
    },
  );

  test(
    'the server is told to refresh once after a complete sync, never after a failed one',
    () async {
      final reader = FakeReader(
        (from, to) => [
          workout(
            'w-${from.toIso8601String()}',
            from.add(const Duration(hours: 6)),
          ),
        ],
      );
      final ok = FakeHealthBackend();
      await service(
        reader,
        ok,
        config: const HealthSyncConfig(historyDays: 90, chunkDays: 30),
      ).importHistory().toList();
      expect(ok.finishes, 1);

      await db
          .delete(db.localMeta)
          .go(); // forget the cursor so this run starts from scratch
      final broken = FakeHealthBackend()..failUploadAt = 1;
      await expectLater(
        service(
          reader,
          broken,
          config: const HealthSyncConfig(historyDays: 90, chunkDays: 30),
        ).importHistory().toList(),
        throwsA(isA<IngestFailure>()),
      );
      expect(broken.finishes, 0);

      final empty = FakeHealthBackend();
      await service(
        FakeReader((_, _) => const []),
        empty,
      ).importHistory().toList();
      expect(
        empty.finishes,
        1,
        reason: 'a sync with nothing new still refreshes the projection',
      );
    },
  );

  test(
    'nothing found yields received == 0 (drives the denied / empty help panel)',
    () async {
      final out = await service(
        FakeReader((_, _) => const []),
        FakeHealthBackend(),
      ).importHistory().toList();
      expect(out.last.summary.received, 0);
    },
  );

  test(
    'manual samples are forwarded as manual (the server makes them tier C)',
    () async {
      final reader = FakeReader(
        (from, _) => [
          workout('m1', DateTime(2026, 11, 20, 8), recording: 'manual'),
        ],
      );
      final backend = FakeHealthBackend();
      await service(
        reader,
        backend,
        config: const HealthSyncConfig(historyDays: 10, chunkDays: 30),
      ).importHistory().toList();
      expect(
        backend.uploads.single.single.toJson()['recording_method'],
        'manual',
      );
    },
  );

  test('steps bucket ids are stable per local day', () {
    expect(
      stepsBucketId(DateTime(2026, 11, 26), DateTime(2026, 11, 27)),
      'steps:2026-11-26',
    );
    expect(
      stepsBucketId(DateTime(2026, 11, 26, 0, 5), DateTime(2026, 11, 27, 0, 5)),
      'steps:2026-11-26',
    );
  });

  test('HkPoint json matches the ingest contract', () {
    final j = workout('w1', DateTime.utc(2026, 11, 20, 1)).toJson();
    expect(
      j.keys,
      containsAll([
        'uuid',
        'type',
        'date_from',
        'date_to',
        'source_id',
        'recording_method',
        'workout',
      ]),
    );
    expect(j['date_from'], '2026-11-20T01:00:00.000Z');
    expect((j['workout'] as Map)['type'], 'RUNNING');
  });

  group('connectHealth', () {
    test('records consent, creates the source, then asks Apple', () async {
      final backend = FakeHealthBackend();
      final reader = FakeReader((_, _) => const []);
      final res = await connectHealth(backend: backend, reader: reader);
      expect(backend.calls, ['consent', 'source']);
      expect(reader.accessRequests, 1);
      expect(res.sheetShown, isTrue);
    });

    test(
      'without consent nothing else happens (no permission sheet)',
      () async {
        final backend = FakeHealthBackend()..failConsent = true;
        final reader = FakeReader((_, _) => const []);
        await expectLater(
          connectHealth(backend: backend, reader: reader),
          throwsStateError,
        );
        expect(backend.calls, ['consent']);
        expect(reader.accessRequests, 0);
      },
    );
  });
}
