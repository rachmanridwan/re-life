import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/cache/quests_service.dart';
import '../../core/errors.dart';

/// Runs a change, then refreshes the numbers. Shows the reason when it fails.
Future<bool> runQuestsAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(QuestsService s) action, {
  String? errorFallback,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final service = ref.read(questsServiceProvider);
    await action(service);
    await service.refreshProjection();
    await ref.read(projectionProvider.notifier).refresh();
    return true;
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e is ServiceFailure
              ? e.message
              : describeError(
                  e,
                  fallback:
                      errorFallback ??
                      'Could not save. Check your connection and try again.',
                ),
        ),
      ),
    );
    return false;
  }
}
