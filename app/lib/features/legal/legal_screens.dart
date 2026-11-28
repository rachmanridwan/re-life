import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';
import '../../l10n/legal_strings.dart';
import '../shared_widgets.dart';

/// Terms, privacy policy and medical disclaimer. Readable signed out (sign-up links here) and signed in.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.doc});
  final LegalDocument doc;

  /// 'terms' | 'privacy' | 'medical'
  static LegalDocument? byId(String id) => switch (id) {
    'terms' => LegalStrings.terms,
    'privacy' => LegalStrings.privacy,
    'medical' => LegalStrings.medical,
    _ => null,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          DetailHeader(
            title: doc.title,
            onBack: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          const SizedBox(height: 12),
          Semantics(
            container: true,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ReColors.proofTint,
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              ),
              child: Text(
                LegalStrings.draftBanner,
                style: ReText.ui(
                  13,
                  weight: 600,
                  color: ReColors.proofText,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            doc.summary,
            style: ReText.ui(15, color: ReColors.bodyOnLight, height: 1.5),
          ),
          const SizedBox(height: 8),
          for (final s in doc.sections) ...[
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(s.heading, style: ReText.heading(16)),
            ),
            const SizedBox(height: 4),
            Text(
              s.body,
              style: ReText.ui(14, color: ReColors.bodyOnLight, height: 1.55),
            ),
          ],
        ],
      ),
    ),
  );
}
