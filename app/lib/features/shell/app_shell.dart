import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';

/// The four-tab frame around Status, Log, Quests and Treasury.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: ReTabBar(
      active: ReTab.values[shell.currentIndex],
      onSelect: (t) => shell.goBranch(
        t.index,
        initialLocation: t.index == shell.currentIndex,
      ),
    ),
  );
}

/// Quests and Treasury arrive in later milestones (ROADMAP M4 and M8).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.body,
  });
  final String title;
  final ReIconId icon;
  final String body;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ReText.heading(20)),
            const SizedBox(height: 24),
            ReCard(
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
                  Text('Coming soon', style: ReText.heading(18)),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: ReText.ui(14, color: ReColors.muted, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
