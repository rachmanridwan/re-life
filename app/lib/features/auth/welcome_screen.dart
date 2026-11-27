import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../design_system/design_system.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  static const _props = [
    (ReIconId.shield, 'Verified stats', 'Sensor and app data, not checkboxes'),
    (ReIconId.levelup, 'Six attributes, 1–99', 'STR, AGI, VIT, INT, DEX, WIL'),
    (ReIconId.lock, 'Private by default', 'Your data stays yours'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDev = ref.watch(appEnvProvider).isDev;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  56 -
                  MediaQuery.paddingOf(context).vertical,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _Logo(),
                      const SizedBox(width: 10),
                      Text(
                        'ReLife',
                        style: ReText.heading(18, color: ReColors.darkText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Your real life,\nas a character sheet.',
                    style: ReText.heading(
                      40,
                      color: ReColors.darkText,
                    ).copyWith(height: 1.05),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Level up from what you actually do. Every stat is backed by real data from your phone, watch and apps.',
                    style: ReText.ui(
                      15,
                      color: ReColors.darkMuted,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 28),
                  for (final (icon, title, sub) in _props) ...[
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: ReColors.darkRaised,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: ReIcon(
                              icon,
                              size: 20,
                              color: ReColors.darkIcon,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: ReText.ui(
                                  15,
                                  weight: 600,
                                  color: ReColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sub,
                                style: ReText.ui(13, color: ReColors.darkMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  const Spacer(),
                  const SizedBox(height: 16),
                  _DarkButton(
                    label: 'Start your Prologue',
                    filled: true,
                    onTap: () => context.push('/signup'),
                  ),
                  const SizedBox(height: 10),
                  _DarkButton(
                    label: 'I already have a character',
                    filled: false,
                    onTap: () => context.push('/login'),
                  ),
                  if (isDev) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () => context.push('/gallery'),
                        child: Text(
                          'Component gallery (dev)',
                          style: ReText.ui(13, color: ReColors.darkMuted),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Large button for dark screens: light fill or outlined.
class _DarkButton extends StatelessWidget {
  const _DarkButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: filled ? ReColors.darkText : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ReRadius.button),
          side: filled
              ? BorderSide.none
              : const BorderSide(color: ReColors.darkBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.button),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            child: Text(
              label,
              style: ReText.ui(
                16,
                weight: 600,
                color: filled ? ReColors.ink : ReColors.darkText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: const Size.square(36), painter: _LogoPainter()),
  );
}

/// The hexagon mark from the Welcome screen (placeholder until the final logo exists).
class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36);
    Path poly(List<double> pts) {
      final p = Path()..moveTo(pts[0], pts[1]);
      for (var i = 2; i < pts.length; i += 2) {
        p.lineTo(pts[i], pts[i + 1]);
      }
      return p..close();
    }

    canvas.drawPath(
      poly([18, 2, 32, 10, 32, 26, 18, 34, 4, 26, 4, 10]),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = ReColors.darkText,
    );
    canvas.drawPath(
      poly([18, 10, 25, 14, 25, 22, 18, 26, 11, 22, 11, 14]),
      Paint()..color = ReColors.accent,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
