# Yellow Stash Chance

Goal: replace GAMMA's "yellow stash after seven quests" with a per-quest chance based on quest money.

## Decisions (agreed with Expand, 2026-12-16)

- Only completed quests whose effects call `reward_stash` roll. A yellow stash replaces the white one.
- Chances (**MCM**): 3 / 7 / 12 / 15 %; money bounds 4000 / 7000 / 11000 (**fixed**, script). Money is the sum
  paid during quest completion divided by the economy reward factor.
- Pity: +1 % per failed roll (**MCM**, 0 = off).
- `no_money` (**MCM**, on): yellow result pays no money. Off: money paid. Items and goodwill always kept.
- `enabled` (**MCM**, on): off = vanilla behaviour, nothing held back.
- Yellow stashes come only from quests (**fixed**): counter `toolkit_reward_count` is kept at 0.

## Files

- `scripts\ysc_yellow_stash.script`: patches `task_manager.task_callback`, `xr_effects.reward_stash`,
  `dialogs.relocate_money`; `scripts\ysc_mcm.script`: defaults and MCM page.

## Related installed mods

- G.A.M.M.A. Rare Stashes Balance: `treasure_manager.set_random_stash` turns a stash yellow from the counter.
- G.A.M.M.A. Quests Rebalance: `xr_effects.reward_stash` and money effects.
- Job to Done - Redone (profile "Claude Test"): winning `task_manager.script`.
- Tasks QoL Pack - Serious: `tasks_fetch` pays fetch quests through `xr_effects.reward_random_money`.
- WearableDevices: `wd_stash` detects yellow stashes by the counter changing (kept working: 1000 -> 0).

## Open items

- Not tested in game.
