# Yellow Stash Chance

Goal: replace GAMMA's "yellow stash after seven quests" with a per-quest chance based on quest money.

## Decisions (agreed with Expand, 2026-12-16)

- Only completed quests whose effects call `reward_stash` roll, once per quest. A yellow stash replaces one white
  one; further stash rewards of the same quest run unchanged.
- Balance (Expand, 2026-12-24; numbers in `docs\notes.md`): one preset Easy / Normal / Hard (**MCM** `balance`) sets the four chances and
  pity; the sliders count only with `custom_balance` (**MCM**, off). Normal: 3 / 7 / 12 / 15 %, pity 1. Money bounds 4000 / 7000 / 11000 (**fixed**, script). Money is the sum
  paid during quest completion divided by the economy reward factor.
- Pity: added per failed roll (**MCM (preset)**, 0 = none).
- `no_money` (**MCM**, on): a yellow result keeps back up to 11000 of the money (**fixed** `MAX_HELD`, times the economy
  factor). Off: money paid. Items and goodwill always kept.
- Fetch quests: lowest chance, money always paid in full (intended, Expand 2026-12-24). Most pay after the roll; six pay
  at once and are recognised by `remove_fetch_item` / `remove_artefact_item`.
- Quests that take quest-only items (`remove_item`, `remove_quest_item`: documents, packages, `ah_*` artefacts) are not fetch
  quests: normal money tiers, up to 11000 kept back (Expand, 2026-12-24).
- `enabled` (**MCM**, on): off = vanilla behaviour, nothing held back.
- Yellow stashes come only from quests (**fixed**): counter `toolkit_reward_count` is kept at 0.

## Files

- `scripts\ysc_yellow_stash.script`: patches `task_manager.task_callback`, `xr_effects.reward_stash`,
  `dialogs.relocate_money`, wraps the fetch and PDA item-pay effects; `scripts\ysc_mcm.script`: presets, defaults and MCM page.
- `tests\unit\roll_test.lua`; test list: `tests.md`; approved numbers and simulation: `docs\notes.md`.

## Related installed mods

- G.A.M.M.A. Rare Stashes Balance: `treasure_manager.set_random_stash` turns a stash yellow from the counter.
- G.A.M.M.A. Quests Rebalance: `xr_effects.reward_stash` and money effects.
- Job to Done - Redone (profile "Claude Test"): winning `task_manager.script`.
- Tasks QoL Pack - Serious: `tasks_fetch` pays fetch quests through `xr_effects.reward_random_money`.
- PDA Expanded (`pdax_tasks.script`): `pmap_compensate_item` / `pmap_compensate_random_item` money stands for items: paid, not counted.
- WearableDevices: `wd_stash` detects yellow stashes by the counter changing (kept working: 1000 -> 0).

## Open items

- 1.0.0 not yet published: no GitHub repository. Same code as 0.2.1; in game all 7 automatic scenarios pass (`docs\history.md`). Left for Expand: MCM page with real clicks (`tests.md`, steps 1-3).
