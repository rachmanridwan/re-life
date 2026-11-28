import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/legal/legal.dart';
import 'package:relife/l10n/legal_strings.dart';

void main() {
  test(
    'the versions recorded when someone agrees are the versions of the text they were shown',
    () {
      expect(LegalVersions.terms, LegalStrings.terms.version);
      expect(LegalVersions.privacy, LegalStrings.privacy.version);
      expect(
        LegalVersions.healthkit,
        LegalStrings.privacy.version,
        reason: 'the health consent wording lives in the privacy policy',
      );
    },
  );

  test(
    'every document has real content and no note to counsel leaked into the app',
    () {
      for (final d in [
        LegalStrings.terms,
        LegalStrings.privacy,
        LegalStrings.medical,
      ]) {
        expect(d.sections.length, greaterThanOrEqualTo(6), reason: d.title);
        for (final s in d.sections) {
          expect(s.heading.trim(), isNotEmpty);
          expect(s.body.trim(), isNotEmpty, reason: '${d.title}: ${s.heading}');
          expect(
            s.body.contains('NOTE FOR COUNSEL'),
            isFalse,
            reason: '${d.title}: ${s.heading}',
          );
        }
      }
    },
  );

  test('the promises the product depends on are in the text', () {
    final privacy = LegalStrings.privacy.sections
        .map((s) => '${s.heading} ${s.body}')
        .join(' ')
        .toLowerCase();
    for (final promise in [
      'never sold',
      'treasury',
      'keychain',
      'singapore',
      'withdraw',
      'delete your account',
      'camera picture',
      'never used for advertising',
    ]) {
      expect(privacy.contains(promise), isTrue, reason: promise);
    }
    expect(
      LegalStrings.terms.sections.map((s) => s.body).join(' ').contains('18'),
      isTrue,
      reason: 'the age',
    );
  });
}
