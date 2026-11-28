import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/cache/privacy_service.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_export.dart';
import 'package:relife/features/treasury/treasury_repository.dart';

void main() {
  group('CSV cells', () {
    test('plain values, commas, quotes and newlines', () {
      expect(csvCell('hello'), 'hello');
      expect(csvCell('a,b'), '"a,b"');
      expect(csvCell('say "hi"'), '"say ""hi"""');
      expect(csvCell('two\nlines'), '"two\nlines"');
      expect(csvCell(null), '');
      expect(csvCell(42), '42');
      expect(csvCell(true), 'true');
    });

    test('a cell that looks like a formula is neutralised (CSV injection)', () {
      for (final bad in ['=SUM(A1)', '+1', '-1+2', '@cmd', '\tx']) {
        expect(csvCell(bad), startsWith("'"), reason: bad);
      }
      expect(csvCell('=HYPERLINK("http://x","y")'), contains("'=HYPERLINK"));
    });

    test('maps and lists become JSON text', () {
      expect(csvCell({'a': 1}), '"{""a"":1}"');
    });
  });

  group('export files', () {
    final export = {
      'exported_at': '2026-11-29T00:00:00Z',
      'tables': {
        'events': [
          {
            'start_at': '2026-11-01T01:00:00Z',
            'end_at': '2026-11-01T02:00:00Z',
            'kind': 'workout',
            'activity': 'running',
            'tier': 'S',
            'hold_reason': null,
            'proof_ref': null,
            'quantity': {'duration_min': 60},
          },
          {
            'start_at': '2026-11-02T01:00:00Z',
            'end_at': '2026-11-02T02:00:00Z',
            'kind': 'workout',
            'activity': '=cmd|calc',
            'tier': 'C',
            'hold_reason': null,
            'proof_ref': null,
            'quantity': {},
          },
        ],
        'profiles': [
          {'id': 'u'},
        ],
      },
    };

    test('the JSON file is the whole document', () {
      final files = exportFiles(export);
      expect(jsonDecode(files['relife-export.json']!), export);
    });

    test('the activity CSV has a header and one row per event, safely', () {
      final lines = exportFiles(export)['relife-activity.csv']!.split('\n');
      expect(
        lines.first,
        'start_at,end_at,kind,activity,tier,hold_reason,proof_ref,quantity',
      );
      expect(lines.length, 3);
      expect(lines[1], contains('running'));
      expect(lines[2], contains("'=cmd|calc"));
    });

    test('an export with no events still has a header', () {
      expect(activityCsv({'tables': {}}), startsWith('start_at,'));
    });
  });

  group('Treasury CSV', () {
    test(
      'entries, budgets, goals and bills come out with names, not ids',
      () async {
        final db = TreasuryDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = TreasuryRepository(db, now: () => DateTime(2026, 11, 28));
        final d0 = await repo.load();
        final food = d0.categories.firstWhere((c) => c.name == 'Food').id;
        await repo.addTransaction(
          kind: 'expense',
          amount: 25000,
          categoryId: food,
          methodId: 1,
          note: 'lunch, with Dina',
        );
        await repo.addTransaction(
          kind: 'expense',
          amount: 5000,
          categoryId: food,
          note: '=1+1',
        );
        await repo.setBudget(food, 900000);
        await repo.addGoal(name: 'Laptop', target: 100, saved: 20);
        await repo.addBill(
          name: 'Rent',
          amount: 1000000,
          dayOfMonth: 5,
          categoryId: food,
        );
        final f = treasuryFiles(await repo.load());
        expect(
          f.keys,
          containsAll([
            'relife-treasury-entries.csv',
            'relife-treasury-budgets.csv',
            'relife-treasury-goals.csv',
            'relife-treasury-bills.csv',
          ]),
        );
        final entries = f['relife-treasury-entries.csv']!.split('\n');
        expect(
          entries.first,
          'date,type,amount_rp,category,paid_with,note,source',
        );
        expect(
          entries.any(
            (l) =>
                l.contains('Food') &&
                l.contains('"lunch, with Dina"') &&
                l.contains('Cash'),
          ),
          isTrue,
        );
        expect(
          entries.any((l) => l.contains("'=1+1")),
          isTrue,
          reason: 'a note cannot run as a formula',
        );
        expect(f['relife-treasury-budgets.csv'], contains('Food,900000'));
        expect(f['relife-treasury-goals.csv'], contains('Laptop,100,20,false'));
        expect(
          f['relife-treasury-bills.csv'],
          contains('Rent,1000000,5,true,2026-11-28'),
        );
      },
    );
  });
}
