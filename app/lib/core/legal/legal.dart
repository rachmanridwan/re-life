/// Versions of the legal documents a user has agreed to, stored in `consents.version`.
///
/// TODO(legal): the wording of the terms, privacy policy and health consent must be written or
/// approved by the owner and legal counsel (AGENTS.md: "Ask the owner before legal wording").
/// Bump the version string whenever the text changes so consent is re-requested.
abstract final class LegalVersions {
  static const terms = 'draft-2026-11-27';
  static const privacy = 'draft-2026-11-27';
  static const healthkit = 'draft-2026-11-27';
}

/// Consent kinds, matching the `consents.kind` check constraint.
abstract final class ConsentKind {
  static const terms = 'terms';
  static const privacy = 'privacy';
  static const healthkit = 'healthkit';
}
