import assert from 'node:assert/strict';
import { test } from 'node:test';

import { validProofUrl } from '../proof.ts';

test('accepts ordinary https links', () => {
  for (const ok of ['https://github.com/jexa/api/pull/212', 'https://www.strava.com/activities/123?x=1', ' https://example.co.id/cert.pdf ']) {
    assert.ok(validProofUrl(ok), ok);
  }
});

test('refuses everything else', () => {
  for (const bad of ['http://example.com/a', 'ftp://example.com', 'javascript:alert(1)', 'https://user:pw@example.com/', 'https://localhost/a', 'https://127.0.0.1/a', 'https://10.0.0.5/a', 'https://[::1]/a', 'https://printer.local/a', 'https://db.internal/a', 'https://nodots/a', 'not a url', '', null, 42, `https://example.com/${'a'.repeat(2100)}`]) {
    assert.equal(validProofUrl(bad), null, String(bad));
  }
});
