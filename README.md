# TeleMed: patient app (prototype)

A telemedicine prototype built in Sep–Oct 2025: a Flutter patient app on
Supabase, a React doctor dashboard, and a small socket.io signalling server.
The app supports English, Hindi and Punjabi.

**Status: work in progress.** The Flutter app builds and runs, but several
features depend on backend pieces that are not in this repo (see
[Status](#status)).

## What's in the repo

| Path | What it is |
|---|---|
| `lib/` | Flutter app (package `telemed`): email auth through Supabase, patient profile and medical details, doctor list, appointment booking, a consultation queue and waiting room, Agora video-call screens, and an offline cache (drift/SQLite) with a sync service. |
| `lib/l10n/` | Translations (`app_en.arb`, `app_hi.arb`, `app_pa.arb`). Code is generated into `lib/generated/l10n/` when you run `flutter pub get`. |
| `sql/` | Supabase schema: run `comprehensive_supabase_setup.sql`, then `jwt_rbac_migration.sql`. Older scripts are in `sql/archive/`. |
| `web_dashboards/doctor-dashboard/` | React 19 + Vite + Ant Design doctor dashboard (queue, patient card, prescription form, WebRTC call through `simple-peer`). |
| `web_dashboards/webrtc-signal/` | Express + socket.io server on port 4000 that relays WebRTC signalling messages. |
| `docs/` | Development notes written while building it. Some describe earlier states of the code. |

There are no screenshots yet.

## Running the Flutter app

Requires Flutter stable (tested with 3.47 / Dart 3.13).

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon public key> \
  --dart-define=AGORA_APP_ID=<agora app id>
```

- Supabase values come from the dashboard: *Project Settings → API*. Without
  them the app starts on a "Supabase is not configured" screen.
- The anon key is designed to be shipped in clients, but it is only safe if
  **Row Level Security is enabled on every table**.
- `AGORA_APP_ID` is only needed for video calls.
- Build targets checked: `flutter build web` and `flutter build apk --debug`.
  iOS/macOS/Windows/Linux folders exist but have not been built.

If you change the drift tables or the `@JsonSerializable` models, regenerate
code with `dart run build_runner build --delete-conflicting-outputs`.

On the web, the offline cache runs on SQLite compiled to WASM:
`web/sqlite3.wasm` and `web/drift_worker.js` come from the
[drift 2.35.3 release](https://github.com/simolus3/drift/releases/tag/drift-2.35.3).
Update them together with the `drift` package.

## Running the dashboard and signalling server

```bash
cd web_dashboards/webrtc-signal && npm install && node server/index.js   # :4000

cd web_dashboards/doctor-dashboard
cp .env.example .env    # set VITE_API_URL, default http://localhost:4000
npm install && npm run dev
```

## Web demo

`.github/workflows/pages.yml` builds the Flutter web app and deploys it to
GitHub Pages on every push to `main`: <https://shaurya-8055.github.io/patient_app/>.
It reads the repository secrets `SUPABASE_URL`, `SUPABASE_ANON_KEY` and
`AGORA_APP_ID`. If they are not set, the deployed page shows the "not
configured" screen.

## Status

Done:
- Flutter UI for auth, onboarding, profile, doctor list, appointments, queue
  and waiting room, video call, and language settings (en/hi/pa).
- Supabase schema with RLS policies and role-based access (`sql/`).
- Local drift database and sync service for offline use.
- The doctor dashboard builds (`npm run build`).

Not finished:
- **Video calls:** the app passes a random session ID as the Agora token.
  Calls will only connect on an Agora project with tokens disabled (testing
  mode) until a token server is added.
- **Edge functions:** the app calls Supabase Edge Functions
  (`analyze-symptoms`, `generate-prescription`, `send-sms`, `process-payment`,
  and others) that are not in this repo, so the AI-symptom, notification and
  payment features have nothing to call.
- **Dashboard backend:** the dashboard requests `/queue`, `/patients/:id` and
  `/prescriptions`, but the signalling server implements none of these REST
  routes. Only the socket.io relay exists.
- **Two video stacks:** the Flutter app uses Agora and the dashboard uses
  WebRTC (`simple-peer`), so a doctor on the dashboard cannot call a patient
  in the app yet.
- **Signalling server:** it broadcasts every message to every client and has
  no authentication, so it is only fit for local testing.
- `flutter analyze` reports no errors but about 380 warnings and lints (unused
  imports, deprecated APIs). Several screens are debug and test tools
  (`auth_debug_screen`, `app_test_screen`, `network_troubleshoot_screen`).
- The tests in `test/` have not kept up with the code: `flutter test` runs 8
  passing and 14 failing tests, and `multilingual_test.dart` fails to load.

## License

[MIT](LICENSE) © 2025 Shaurya Shakya
