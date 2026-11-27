import 'package:flutter/material.dart';

import '../core/cache/projection_providers.dart';
import '../core/format.dart';
import '../design_system/design_system.dart';

/// Grey placeholder block shown while the first data loads.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height = 16, this.width, this.radius = 8});
  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: ReColors.track,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Loading state for a screen made of cards.
class SkeletonCards extends StatelessWidget {
  const SkeletonCards({super.key, this.count = 3});
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: ExcludeSemantics(
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Skeleton(height: 20, width: 140),
                    SizedBox(height: 14),
                    Skeleton(height: 56),
                    SizedBox(height: 10),
                    Skeleton(height: 14, width: 220),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Centered empty / error panel with an optional action.
class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });
  final ReIconId icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ReCard(
    child: Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: ReColors.paper,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(child: ReIcon(icon, size: 24)),
        ),
        const SizedBox(height: 14),
        Text(title, style: ReText.heading(18), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(
          body,
          style: ReText.ui(14, color: ReColors.muted, height: 1.5),
          textAlign: TextAlign.center,
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: 16),
          ReButton(label: actionLabel!, onPressed: onAction),
        ],
      ],
    ),
  );
}

/// "Syncing…", "Offline, showing data from 4 h ago" or nothing at all.
class SyncStrip extends StatelessWidget {
  const SyncStrip({
    super.key,
    required this.status,
    required this.syncedAt,
    required this.onRetry,
    DateTime? now,
  }) : _now = now;
  final SyncStatus status;
  final DateTime? syncedAt;
  final VoidCallback onRetry;
  final DateTime? _now;

  @override
  Widget build(BuildContext context) {
    if (!status.refreshing && status.error == null)
      return const SizedBox.shrink();
    final offline = status.error != null && !status.refreshing;
    final when = syncedAt == null
        ? null
        : ago(syncedAt!.toLocal(), _now ?? DateTime.now());
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: offline ? ReColors.proofTint : ReColors.accentTintSoft,
          borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
        ),
        child: Row(
          children: [
            if (status.refreshing)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ReColors.accentText,
                ),
              )
            else
              const ReIcon(ReIconId.cloud, size: 16, color: ReColors.proofText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                status.refreshing
                    ? 'Syncing…'
                    : 'Offline. Showing saved data${when == null ? '' : ' from $when'}.',
                style: ReText.ui(
                  12,
                  weight: 600,
                  color: offline ? ReColors.proofText : ReColors.accentText,
                ),
              ),
            ),
            if (offline)
              TextButton(
                onPressed: onRetry,
                child: Text(
                  'Retry',
                  style: ReText.ui(12, weight: 600, color: ReColors.proofText),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 44 pt back button used by the detail screens.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.leading,
    this.trailing,
  });
  final String title;
  final VoidCallback onBack;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ReIconButton(
        icon: ReIconId.back,
        semanticLabel: 'Back',
        onPressed: onBack,
      ),
      const SizedBox(width: 8),
      ?leading,
      if (leading != null) const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: ReText.heading(18),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      ?trailing,
    ],
  );
}
