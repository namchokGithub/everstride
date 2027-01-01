# Architecture Decisions

## ADR-001: Flutter over Native Kotlin

Reason:

- Faster UI iteration
- Cross-platform potential
- Health Connect is sufficient for MVP

## ADR-002: Supabase over Firebase

Reason:

- PostgreSQL
- Relational game data
- Learning goal
- Easier future backend integration

## ADR-003: No Go API during MVP

Reason:

- Reduce infrastructure complexity
- Validate game loop first

Revisit when:

- Anti-cheat is required
- Competitive features are introduced
- Server-authoritative economy is needed

## ADR-004: flutter_dotenv over --dart-define-from-file for environment configuration

Reason:

- `.gitignore` already anticipated a dotenv-style `.env` file before this decision
- Runtime file load (`Env.load()`) keeps config out of build command lines and CI configs
- `.env.example` gives contributors an obvious, self-documenting template to copy

Trade-off:

- Adds one dependency (`flutter_dotenv`) and requires declaring `.env` as a Flutter asset
- `--dart-define-from-file` would avoid the dependency and bundle nothing into the compiled asset bundle, at the cost of a longer run command and one more file to keep in sync per environment

Revisit when:

- Multiple environments (dev/staging/prod) need separate configs and the asset-bundling approach becomes awkward

## ADR-005: `health` package (carp.dk) for Health Connect integration

Reason:

- Actively maintained, verified publisher on pub.dev, wraps both Health Connect (Android) and HealthKit (iOS) behind one API — keeps a future iOS port possible without swapping the data source
- Covers everything Phase 1 needs directly: SDK availability (`getHealthConnectSdkStatus`), permission request/check (`requestAuthorization`, `hasPermissions`), and reads (`getTotalStepsInInterval`)
- Avoids hand-writing a native Kotlin bridge to the Health Connect Client SDK, which would mean maintaining platform channel code ourselves for something this package already handles

Trade-off:

- One more third-party dependency to track for breaking changes (the package is pre-1.0-style versioned, `^13.x`, and has shipped breaking API changes across majors before)
- `MainActivity` must extend `FlutterFragmentActivity` instead of `FlutterActivity` for the permission-request flow to work — a platform-specific constraint imposed by the package

Revisit when:

- An iOS build is actually planned and HealthKit behavior under this package needs validating
- The package stalls or a Health Connect API gap forces a workaround

## ADR-006: The Adventure progress screen runs after the save

Reason:

- The UX board shows an exploring screen, but the game rules resolve an Adventure immediately
- Saving the cost and rewards first means that skipping, going back, or closing the app cannot lose or duplicate them

Trade-off:

- The progress bar shows a fixed 2.5 seconds, not real progress
- The button says "Skip" instead of the board's "End Early", because nothing ends early

Revisit when:

- Timed Adventures get their own game rules
