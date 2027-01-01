# Everstride Features

What the player can do in the current build. This is an overview; the linked game-design documents hold the full rules, and [PROGRESS.md](PROGRESS.md) tracks delivery status.

All numbers are temporary MVP values taken from the code on 2027-01-01. See [Balancing](game-design/balancing.md) for the tuning policy.

## Core loop

```text
Real-world steps → Energy → Adventures and Quests → EXP and Gold → Character progression
```

## Health sync

- Reads step counts from Android Health Connect.
- The first sync covers the last 7 days, including today.
- Steps sync when Camp opens, when the app returns to the foreground, and when
  the player taps the step counter.
- Steps that have already been rewarded are never rewarded again.

## Energy

- 100 steps earn 1 Energy. Leftover steps carry over to the next sync.
- Energy has no cap.
- Energy is spent on Adventures.

Rules: [Energy system](game-design/energy-system.md)

## Adventures

There is one Adventure, Greenwood Trail. It resolves and saves immediately. A short exploring scene, which the player can skip, leads to the result screen.

| Difficulty | Energy cost | EXP | Gold |
| ---------- | ----------- | --- | ---- |
| Easy       | 10          | 25  | 10   |
| Normal     | 20          | 55  | 22   |
| Hard       | 30          | 90  | 36   |

Rules: [Adventure system](game-design/adventure-system.md)

## Trail Supplies

- An optional 30 Gold purchase for a single Adventure run.
- Multiplies that run's EXP and Gold by 1.5, rounded down.
- This is currently the only way to spend Gold. The extra Gold (5, 11, or 18 by difficulty) never covers the cost, so the purchase trades Gold for EXP.

Rules: [Economy](game-design/economy.md)

## Daily Quests

Three quests are available each day. Players claim rewards from the Journal.

| Quest                | EXP | Gold |
| -------------------- | --- | ---- |
| Walk 1,000 steps     | 10  | 5    |
| Walk 3,000 steps     | 20  | 10   |
| Complete 1 Adventure | 15  | 10   |

Rules: [Daily Quests](game-design/quests.md)

## Character progression

- Reaching the next level takes the current level × 100 EXP. Extra EXP carries over.
- Levels do not yet affect stats or unlock content.

Rules: [Player progression](game-design/progression.md)

## Settings

- **Goals:** a daily step goal from 1,000 to 50,000. It changes only the progress bar on Camp, not Energy or rewards.
- **Appearance:** System, Light, or Dark. Scenes such as Camp always use daylight colors.
- Both settings stay on the device and are not part of Cloud Backup.

## Cloud Backup

- Optional email and password account through Supabase. The game is fully playable locally without one.
- Backs up Player state, daily health sync records, and Daily Quests.
- A new device with an existing backup must choose Restore or Replace.
- Safe for one primary device only. Playing on several devices can overwrite newer progress with older progress.

## Not available yet

- Inventory and items
- Conflict-safe play on multiple devices (Phase 7.1)
