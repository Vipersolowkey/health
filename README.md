# Smart Health Assistant

Smart Health Assistant is a production-oriented Flutter MVP for voice-first health support. The product focuses on empathetic stress support, food and symptom screening, explainable summaries, session history, and urgent safety escalation.

The app is intentionally positioned as a support and screening product. It is not a doctor, not a diagnosis engine, and not a substitute for professional medical care.

## What is integrated now

### Fully integrated in the Flutter app

- Flutter app architecture split into `presentation`, `domain`, and `data`
- Email/password authentication flow with Firebase Auth or mock local mode
- Persistent profile storage with Firebase Firestore or local storage
- Voice-first conversation UI with:
  - transcript bubbles
  - microphone action orb
  - listening / processing / responding / error states
  - typed fallback input
- Deterministic screening engine for:
  - stress support
  - food + symptom screening
  - urgent safety escalation
- Explainable summary generation with contributing factors and recommendations
- Firestore-backed voice session history and message persistence
- Local fallback voice mode using `speech_to_text` + `flutter_tts`

### Real backend/API integration implemented

- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Functions callable endpoint for AI conversation turns
- OpenAI text fallback orchestration through Cloud Functions via `voiceConversationTurn`

### Scaffolded cleanly for next step integration

- OpenAI Realtime API session abstraction in Flutter via `OpenAIRealtimeService`
- Cloud Functions callable `createRealtimeSession` for secure realtime session bootstrap
- Realtime audio transport wiring on the Flutter client is still scaffolded, not fully completed
- Firebase Cloud Messaging is added as a dependency but reminder flows are not yet built

## Product flows

### 1. Stress support

- User starts a voice conversation
- Assistant asks about stress, sleep, fatigue, pressure, focus, and overload
- User ends the session
- App saves a structured summary with:
  - risk level
  - explanation points
  - stress factors
  - next-step recommendations

### 2. Food + symptom screening

- User describes symptoms and recent food or drink intake
- Assistant follows up on timing, severity, hydration, sleep, and stress
- App generates a preliminary screening summary with:
  - possible contributors
  - symptom and food factors
  - safe next-step guidance

### 3. Safety escalation

If the conversation includes urgent signals such as chest pain, severe breathing difficulty, fainting, stroke-like symptoms, severe allergic reaction, or self-harm language, the app stops the normal summary path and opens the urgent safety screen.

## Architecture

The repo is organized feature-first with clear layers:

- `lib/core`: app config, providers, router, theme, shared widgets
- `lib/features/auth`: auth screens, repository, controller
- `lib/features/profile`: profile model, repository, controller, screen
- `lib/features/voice`: conversation models, session repository, screening services, controllers, screens, widgets
- `lib/shared`: local persistence helpers
- `functions`: secure backend boundary for OpenAI and orchestration

Key abstractions:

- `VoiceConversationService`
- `OpenAIRealtimeService`
- `HealthScreeningService`
- `StressSupportService`
- `SessionRepository`
- `SpeechOutputService`
- `SafetyService`

## Important files

- `/D:/healt/lib/core/router/app_router.dart`
- `/D:/healt/lib/features/home/presentation/screens/home_screen.dart`
- `/D:/healt/lib/features/voice/presentation/controllers/voice_controller.dart`
- `/D:/healt/lib/features/voice/presentation/screens/voice_conversation_screen.dart`
- `/D:/healt/lib/features/voice/data/services/rule_based_health_screening_service.dart`
- `/D:/healt/lib/features/voice/data/repositories/firestore_session_repository.dart`
- `/D:/healt/functions/index.js`
- `/D:/healt/firestore.rules`
- `/D:/healt/firestore.indexes.json`

## Required environment variables

### Flutter app `--dart-define`

- `USE_MOCK_SERVICES=true|false`
- `FIREBASE_API_KEY`
- `FIREBASE_APP_ID`
- `FIREBASE_MESSAGING_SENDER_ID`
- `FIREBASE_PROJECT_ID`
- `FIREBASE_AUTH_DOMAIN`
- `FIREBASE_STORAGE_BUCKET`
- `FIREBASE_IOS_BUNDLE_ID`
- `FUNCTIONS_REGION`

See `/D:/healt/firebase_env.example.json`.

### Cloud Functions environment

Create `functions/.env` or set Firebase Functions secrets/environment for:

- `OPENAI_API_KEY`
- `OPENAI_MODEL`
- `OPENAI_REALTIME_MODEL`

See `/D:/healt/functions/.env.example`.

## Firebase setup

1. Create a Firebase project.
2. Enable Authentication with Email/Password.
3. Create a Firestore database in production or test mode.
4. Apply rules:

```bash
firebase deploy --only firestore:rules
```

5. Apply indexes:

```bash
firebase deploy --only firestore:indexes
```

6. Deploy Cloud Functions after configuring OpenAI environment variables.

## Cloud Functions deployment

From the repo root:

```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

The scaffolded functions are:

- `voiceConversationTurn`
  - secure server-side OpenAI text orchestration
  - returns a safe assistant reply
  - falls back to deterministic local phrasing if OpenAI is unavailable
- `createRealtimeSession`
  - secure bootstrap point for OpenAI Realtime session creation
  - intended to return a client secret/session token for future low-latency audio transport

## Local development

### Mock/local mode

Use this when Firebase or OpenAI is not configured yet:

```bash
flutter pub get
flutter run --dart-define=USE_MOCK_SERVICES=true
```

What works in mock mode:

- auth flow with local persistence
- profile save/load
- voice transcript history
- typed + speech input fallback
- local TTS output
- deterministic screening summaries

### Firebase/API mode

```bash
flutter pub get
flutter run ^
  --dart-define=USE_MOCK_SERVICES=false ^
  --dart-define=FIREBASE_API_KEY=... ^
  --dart-define=FIREBASE_APP_ID=... ^
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... ^
  --dart-define=FIREBASE_PROJECT_ID=... ^
  --dart-define=FIREBASE_AUTH_DOMAIN=... ^
  --dart-define=FIREBASE_STORAGE_BUCKET=... ^
  --dart-define=FIREBASE_IOS_BUNDLE_ID=...
```

In this mode:

- auth uses Firebase Auth
- profile/session/history use Firestore
- assistant text turns use Cloud Functions
- OpenAI text orchestration can run securely on the backend

## Testing

Tests currently cover:

- deterministic stress scoring
- deterministic food/symptom screening
- urgent safety keyword detection
- conditional question engine from the earlier assessment flow
- validator behavior
- Firestore/local serialization for assessments and voice sessions
- risk badge widget

Run tests:

```bash
flutter test
```

## Weaknesses fixed in this upgrade

- Replaced form-first dashboard direction with a true voice-first dashboard
- Added real Cloud Functions boundary for OpenAI calls instead of mock-only conversation flow
- Fixed voice session persistence so initial assistant messages are saved in the message subcollection
- Moved Firestore session timestamps to real `Timestamp` values for stable sorting/querying
- Added explainable summary screens and session detail views
- Added safety interruption behavior in the voice conversation controller
- Removed major Vietnamese UI copy from the primary product flow and switched the visible experience to English

## Known gaps

- Full OpenAI Realtime audio transport is architected and scaffolded, but the client-side WebRTC or websocket transport is not fully implemented yet.
- Firebase Cloud Messaging reminders are not implemented yet.
- There is no full end-to-end integration test in this environment.
- Existing legacy text assessment screens still remain in the repo, but the primary navigation is now voice-first.
- Accessibility polish can still improve, especially for transcript semantics and larger motion-reduction options.

## Self-review

### Strongest parts now

- The app now has a coherent product story: voice-first conversation, explainable results, saved history, safety escalation, and secure backend boundaries.
- Sensitive OpenAI calls are routed through Cloud Functions instead of the Flutter client.
- The MVP still works in fallback mode when the Realtime path is not fully available.

### Top product weaknesses still remaining

- Realtime voice transport is not end-to-end complete yet.
- Food/symptom logic is still deterministic and intentionally conservative.
- Push reminders and deeper settings/preferences are not finished.

## Important note about this environment

I could not run `flutter pub get`, `flutter test`, or `flutter run` inside this session because the current machine environment does not expose `flutter` in PATH. The codebase was upgraded directly, but you should run the commands locally on a machine with Flutter SDK installed to verify build/runtime behavior.

