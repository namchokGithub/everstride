# Everstride

**Every step shapes your journey.**

Everstride is an Android-first, health-powered RPG. Walking in real life earns Energy, which players spend on Adventures to level up their character.

```text
Real-world steps → Energy → Adventures and Quests → EXP and Gold → Character progression
```

## Repository layout

| Folder                                              | Contents                                                                        |
| --------------------------------------------------- | ------------------------------------------------------------------------------- |
| [`everstride-mobile/`](everstride-mobile/README.md) | Flutter application                                                             |
| [`everstride-docs/`](everstride-docs/README.md)     | Product, game design, architecture, and planning docs, plus Supabase migrations |

## Quick start

You need the Flutter SDK, Android Studio with the Android SDK, and an emulator or device running Android 8.0 (API 26) or higher.

```sh
git clone https://github.com/namchokGithub/everstride.git
cd everstride/everstride-mobile
flutter pub get
cp .env.example .env
flutter run
```

Run all Flutter and Dart commands from `everstride-mobile/`. The Supabase values in `.env` are optional; without them the game is fully playable locally, but Cloud Backup is unavailable. See the [mobile README](everstride-mobile/README.md) for configuration and Health Connect testing.

## Contributing

- Read [AGENTS.md](AGENTS.md) for the working rules. They apply to contributors and AI agents across both folders.
- Check [PROGRESS.md](everstride-docs/PROGRESS.md) for current status and next tasks.
- Check [DECISIONS.md](everstride-docs/DECISIONS.md) before proposing an architectural change.
- Keep a code change and its related documentation in the same commit or pull request.

## Status

Early MVP development. Cloud Backup currently supports one primary device; simultaneous play on multiple devices is not yet conflict-safe.

## License

The mobile app is licensed under the [MIT License](everstride-mobile/LICENSE).
