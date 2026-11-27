# App environment

The app only gets **public client values**: the Supabase URL and the anon (publishable) key.
Service-role keys, OAuth secrets and API keys live in the repo-root `.env` / Edge Function
secrets and must never reach the app bundle (AGENTS.md rule 8). Do not load the root `.env`
as a Flutter asset.

```
cp env/dev.example.json env/dev.json      # fill in real values; git-ignored
flutter run --flavor dev --dart-define-from-file=env/dev.json
flutter build ios --flavor prod --dart-define-from-file=env/prod.json
```

Local Supabase (ReLife uses ports 544xx): URL `http://127.0.0.1:54421`, key from `supabase status`.
Without these values the app and the component gallery still run; the first code that needs
Supabase calls `AppEnv.requireSupabase()` and fails with a clear message.
