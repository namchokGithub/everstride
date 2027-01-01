import 'package:drift/native.dart';
import 'package:everstride/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

// Tables exactly as older releases created them. Don't update these when the
// schema changes: they stand for databases already on players' devices.
const _healthDaily =
    'CREATE TABLE health_daily (date TEXT NOT NULL, '
    'total_steps INTEGER NOT NULL, rewarded_steps INTEGER NOT NULL, '
    'last_synced_at INTEGER NOT NULL, PRIMARY KEY (date))';
const _playerV2 =
    'CREATE TABLE player (id INTEGER NOT NULL, level INTEGER NOT NULL, '
    'exp INTEGER NOT NULL, energy INTEGER NOT NULL, gold INTEGER NOT NULL, '
    'pending_steps INTEGER NOT NULL, PRIMARY KEY (id))';
const _playerV4 =
    'CREATE TABLE player (id INTEGER NOT NULL, level INTEGER NOT NULL, '
    'exp INTEGER NOT NULL, energy INTEGER NOT NULL, gold INTEGER NOT NULL, '
    'pending_steps INTEGER NOT NULL, '
    'has_reconciled_historical_steps INTEGER NOT NULL DEFAULT 0, '
    'PRIMARY KEY (id))';
const _settingsV3 =
    'CREATE TABLE app_settings (id INTEGER NOT NULL, '
    'onboarding_completed INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (id))';
const _settingsV7 =
    'CREATE TABLE app_settings (id INTEGER NOT NULL, '
    'onboarding_completed INTEGER NOT NULL DEFAULT 0, '
    'linked_cloud_user_id TEXT NULL, PRIMARY KEY (id))';
const _seedCursors =
    'CREATE TABLE debug_step_seed_cursors (date TEXT NOT NULL, '
    'next_slot INTEGER NOT NULL, PRIMARY KEY (date))';
const _quests =
    'CREATE TABLE daily_quest_instances (id TEXT NOT NULL, '
    'quest_id TEXT NOT NULL, date TEXT NOT NULL, objective_type TEXT NOT NULL, '
    'target INTEGER NOT NULL, progress INTEGER NOT NULL, status TEXT NOT NULL, '
    'exp_reward INTEGER NOT NULL, gold_reward INTEGER NOT NULL, '
    'claimed_at INTEGER NULL, PRIMARY KEY (id))';
const _metrics =
    'CREATE TABLE metric_events (id INTEGER NOT NULL PRIMARY KEY '
    'AUTOINCREMENT, occurred_at INTEGER NOT NULL, local_date TEXT NOT NULL, '
    'event_type TEXT NOT NULL, payload TEXT NOT NULL)';

const _healthRow =
    "INSERT INTO health_daily VALUES ('2026-12-31', 900, 800, 0)";
const _playerRow =
    'INSERT INTO player (id, level, exp, energy, gold, pending_steps) '
    'VALUES (0, 2, 145, 143, 71, 40)';

AppDatabase _open(int version, List<String> statements) {
  final database = AppDatabase(
    NativeDatabase.memory(
      setup: (raw) {
        statements.forEach(raw.execute);
        raw.execute('PRAGMA user_version = $version');
      },
    ),
  );
  addTearDown(database.close);
  return database;
}

void main() {
  test('version 8 keeps the player, linked account, and onboarding', () async {
    final database = _open(8, [
      _healthDaily,
      _playerV4,
      _settingsV7,
      _seedCursors,
      _quests,
      _metrics,
      _healthRow,
      _playerRow,
      "INSERT INTO app_settings VALUES (0, 1, 'user-1')",
    ]);

    final settings = await database.select(database.appSettings).getSingle();
    expect(settings.onboardingCompleted, isTrue);
    expect(settings.linkedCloudUserId, 'user-1');
    expect(settings.dailyStepGoal, 10000);
    expect(settings.themeMode, 'system');

    final player = await database.select(database.player).getSingle();
    expect(player.level, 2);
    expect(player.exp, 145);
    expect(player.energy, 143);
    expect(player.gold, 71);
    expect(player.pendingSteps, 40);

    final health = await database.select(database.healthDaily).getSingle();
    expect(health.rewardedSteps, 800);
  });

  for (final (version, statements, hasPlayer) in [
    (1, [_healthDaily, _healthRow], false),
    (2, [_healthDaily, _healthRow, _playerV2, _playerRow], true),
    (3, [_healthDaily, _healthRow, _playerV2, _playerRow, _settingsV3], true),
  ]) {
    test('version $version upgrades to the current schema', () async {
      final database = _open(version, statements);
      // Reading every table fails if any column is missing.
      for (final table in database.allTables) {
        await database.select(table).get();
      }
      final health = await database.select(database.healthDaily).getSingle();
      expect(health.rewardedSteps, 800);
      if (hasPlayer) {
        final player = await database.select(database.player).getSingle();
        expect(player.energy, 143);
      }
    });
  }
}
