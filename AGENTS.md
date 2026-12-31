# Everstride — Agent Instruction

## Workspace

Everstride is a single git repository with two main folders:

- `everstride-docs/`: product, planning, and architecture docs
- `everstride-mobile/`: the Flutter application

This file lives at the repository root and applies to both folders. Doc paths in this file are relative to `everstride-docs/`, and code paths such as `lib/` and `test/` are relative to `everstride-mobile/`. Run all Flutter and Dart commands from `everstride-mobile/`. Keep a code change and its related documentation in the same commit or pull request.

## Before Editing

Before making changes:

1. Inspect the existing implementation first.
2. Read the project context and current progress.
3. Read the active implementation plan for the current task.
4. Read only the game-design/spec documents relevant to the feature being changed.
5. Verify documentation assumptions against the current code before editing.

Do not redesign architecture unnecessarily.

Prefer small, reviewable changes.

Preserve existing naming conventions and project structure unless there is a clear reason to change them.

## Required Reading

Always read:

- `CONTEXT.md`
- `PROGRESS.md`: only the current status, the next goals, and the phase relevant to the task. The rest is history; do not read the whole file by default.
- the active plan under `plans/` and its matching spec under `specs/`, if one exists

Then read the relevant design documents for the feature.

Examples:

### Player progression

- `game-design/core-loop.md`
- `game-design/progression.md`
- `game-design/energy-system.md`

### Adventure

- `game-design/core-loop.md`
- `game-design/progression.md`
- `game-design/energy-system.md`
- `game-design/adventure-system.md`

Do not read every document in the repository unless the task actually requires it.

## Source of Truth

Use the following order when understanding the project:

1. User's current instruction
2. Current implementation / tests
3. Active implementation plan or approved spec
4. Game-design documents
5. `PROGRESS.md`
6. `CONTEXT.md`
7. Older documentation

If documentation and code disagree:

- Do not silently choose one.
- Inspect the surrounding implementation and recent changes.
- Preserve currently working behavior unless the task explicitly requires changing it.
- Surface meaningful inconsistencies when they affect the requested work.

Do not assume older plans still describe the current implementation.

## Flutter

- Keep business logic out of widgets.
- Use Riverpod for application state.
- Use GoRouter for navigation.
- Access external systems through repositories.

## Health

- Health Connect must only be accessed through HealthRepository. The only exception is the debug step seeder, which writes test steps directly and must stay behind `kDebugMode`.
- Permission denial must not crash the app.

## Supabase

- Do not call Supabase directly from UI.
- Never use service-role keys in Flutter.
- Respect RLS.

## Rewards

- Never award the same steps, Quest claim, or Adventure completion twice, including after a retry, an app restart, or a cloud restore.
- Spend costs and grant rewards atomically; a failure must not leave partial state.

## Local Database (Drift)

When changing a table in `lib/core/database/app_database.dart`:

- Increment `schemaVersion` and add the matching `onUpgrade` step. Existing player data must survive the upgrade.
- Regenerate code with `dart run build_runner build`. Never edit `*.g.dart` by hand.
- Check whether the cloud snapshot and restore flow must change too.

## Cloud Saves

- Never overwrite an existing remote save from a newly linked device until the player explicitly chooses Restore or Replace.
- Never merge two snapshots by adding their Energy or Gold together.
- Multi-device play is not conflict-safe yet. Do not present it as supported.

## Game Design

Game-design documents define gameplay intent and rules.

Implementation plans define how approved rules are implemented.

Do not invent or finalize unresolved game mechanics while coding.

If a required gameplay rule is missing or ambiguous:

- Prefer the approved game-design document.
- If it is still unresolved and materially affects implementation, surface the question rather than silently inventing a permanent rule.

Temporary MVP values should remain clearly identifiable as temporary.

## Testing

Run `dart format .` and `flutter analyze` freely.

Write tests alongside reward and progression logic.

Run the test files relevant to your change freely, for example `flutter test test/features/quest`. Ask before running the full test suite.

## Git

- Do not commit (or run any command that creates a commit) unless the user explicitly authorizes it for the current run. Authorization recorded in an older plan does not carry over. Otherwise, leave staging and committing to the user.
- Do not add a `Co-Authored-By` trailer to commits.
- Do not push unless the user asks for it separately. Permission to commit is not permission to push.

## Error Handling and Logging

Use the project's `Result<T>` / `Ok<T>` / `Err<T>` boundaries where established.
Do not allow raw external/database exceptions to cross repository/use-case boundaries when the existing architecture wraps them.
Use the existing AppLogger.
Do not log sensitive health information unnecessarily.

Expected gameplay outcomes such as "Not enough energy" are not system crashes.

## Documentation

When a change materially affects:

- architecture,
- game rules,
- project progress,
- database schema,
- setup instructions,
- or an accepted technical decision,

update the relevant documentation when the current task includes documentation work.

Avoid copying the same detailed information into multiple documents.

Preferred responsibilities:

```
CONTEXT.md
= What Everstride is and the current architectural context

PROGRESS.md
= What has been implemented and what comes next

DECISIONS.md
= Why major decisions were made

game-design/
= Gameplay rules and intent

specs/
= Approved design rationale for a specific feature

plans/
= Implementation tasks and execution order

AGENTS.md (repository root)
= How agents should work in the repository
```

### Commit Message

- Use Conventional Commits: `<type>(<scope>): <summary>` (omit scope when not identifiable).
- Include a ticket reference when applicable, following the project's convention. Do not invent ticket references.
- Keep the subject line within 100 characters.
- Describe the actual purpose and impact of the change, not incidental syntax or whitespace noise. Use an appropriate type for intentionally formatting-only changes.
- When asked to generate a message for an upcoming commit, inspect Git status first. If staged changes exist, use only staged changes; otherwise inspect relevant unstaged changes and new files. Never mix staged and unstaged changes for a staged commit message.
- When suggesting a message at task completion, describe only changes made for the current task, excluding unrelated user changes, regardless of staging state.

Example: `fix(sync): preserve local drafts until remote writes succeed`
