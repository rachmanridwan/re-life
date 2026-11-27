import 'package:flutter/material.dart';

import '../re_icon.dart';
import '../tokens.dart';

enum ReTab {
  status('Status', ReIconId.status),
  log('Log', ReIconId.log),
  quests('Quests', ReIconId.quests),
  treasury('Treasury', ReIconId.treasury);

  const ReTab(this.label, this.icon);
  final String label;
  final ReIconId icon;
}

/// Bottom navigation: 84 pt tall (incl. home-indicator padding), 4 tabs.
class ReTabBar extends StatelessWidget {
  const ReTabBar({super.key, required this.active, required this.onSelect});

  final ReTab active;
  final ValueChanged<ReTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Main',
      child: Container(
        height: 84,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
        decoration: const BoxDecoration(
          color: ReColors.surface,
          border: Border(top: BorderSide(color: ReColors.border)),
        ),
        child: Row(
          children: [
            for (final t in ReTab.values)
              Expanded(
                child: _TabItem(
                  tab: t,
                  selected: t == active,
                  onTap: () => onSelect(t),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final ReTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? ReColors.ink : ReColors.tabInactive;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ReIcon(tab.icon, size: 22, color: fg),
              const SizedBox(height: 4),
              Text(
                tab.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                // The bar has a fixed height; cap Dynamic Type so labels stay on one line.
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: ReText.ui(11, weight: selected ? 600 : 500, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
