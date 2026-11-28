/// Versions of the legal documents a user has agreed to, stored in `consents.version`.
///
/// The text itself is in docs/legal/*.md (see docs/legal/README.md); a test keeps these strings equal to the
/// versions written there.
///
/// TODO(legal): the wording of the terms, privacy policy and health consent must be written or
/// approved by the owner and legal counsel (AGENTS.md: "Ask the owner before legal wording").
/// Bump the version string whenever the text changes so consent is re-requested.
abstract final class LegalVersions {
  static const terms = 'draft-2026-11-29';
  static const privacy = 'draft-2026-11-29';
  static const healthkit = 'draft-2026-11-29';
}

/// Consent kinds, matching the `consents.kind` check constraint.
abstract final class ConsentKind {
  static const terms = 'terms';
  static const privacy = 'privacy';
  static const healthkit = 'healthkit';
}
