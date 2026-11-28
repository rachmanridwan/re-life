import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../core/backend/backend.dart';
import '../../core/cache/privacy_service.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/providers.dart';
import '../../core/notifications/reminders.dart';
import '../treasury/treasury_repository.dart';

final privacyServiceProvider = Provider<PrivacyService>(
  (ref) => SupabasePrivacyService(ref.watch(supabaseClientProvider)),
);

/// Hands files to the iOS share sheet. The person chooses where they go; the app sends them nowhere.
abstract class FileSharer {
  Future<void> share(Map<String, String> files, {required String subject});
}

class SharePlusFileSharer implements FileSharer {
  @override
  Future<void> share(
    Map<String, String> files, {
    required String subject,
  }) async {
    final dir = await Directory.systemTemp.createTemp('relife_share');
    try {
      final paths = <String>[];
      for (final e in files.entries) {
        final f = File(p.join(dir.path, e.key));
        await f.writeAsString(e.value);
        paths.add(f.path);
      }
      await SharePlus.instance.share(
        ShareParams(files: [for (final x in paths) XFile(x)], subject: subject),
      );
    } finally {
      // The copies in the temp folder are removed as soon as the sheet closes.
      await dir.delete(recursive: true);
    }
  }
}

final fileSharerProvider = Provider<FileSharer>((_) => SharePlusFileSharer());

/// Removes everything this phone keeps for the signed-in person: the Treasury file and its Keychain key, the
/// cache and sync cursor, and the reminders. Used when the account is deleted. Every step is tried even if an
/// earlier one fails (the account is already gone from the server, so the phone must still end up signed out
/// and as clean as it can be). Returns how many steps failed.
Future<int> wipeThisPhone(WidgetRef ref, String userId) async {
  var failed = 0;
  Future<void> attempt(Future<void> Function() step) async {
    try {
      await step();
    } catch (_) {
      failed++;
    }
  }

  await attempt(() async {
    // Wait for the connection to close: a file that is still open can be left behind.
    try {
      await ref.read(treasuryDatabaseProvider)?.close();
    } catch (_) {}
    ref.invalidate(treasuryDatabaseProvider);
    await ref.read(treasuryStorageProvider).erase(userId);
  });
  await attempt(() => ref.read(appDatabaseProvider).wipeUserData());
  await attempt(() => ref.read(reminderServiceProvider).cancelAll());
  ref.invalidate(projectionProvider);
  return failed;
}

/// Local flag: the person has opened the Privacy center (Training chapter 6). It stays on the phone; the server
/// only ever checks the to-do for that chapter.
const privacyOpenedKey = 'training.privacy_opened';

final privacyOpenedProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.read(appDatabaseProvider).getMeta(privacyOpenedKey) == '1',
);
