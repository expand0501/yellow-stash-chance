# Code review: Yellow Stash Chance 0.1.0

Date: 2026-12-16. Profiles checked: `Claude Test` (active), `G.A.M.M.A` (base); effect code also seen in gamma-dev2.
Scope: all scripts and MCM. Source review only: nothing was run in game. Status: all four fixed in 0.1.1 (offline simulation passed; not tested in game).

## Findings

### 1. Medium: several `reward_stash` calls in one quest collapse into one (verified)
[ysc_yellow_stash.script](../../src/gamedata/scripts/ysc_yellow_stash.script): `pending.stash` holds only the last call.
- Trigger: `snitch_top_10_task` (G.A.M.M.A. Dynamic Tasks Balance, `tm_bar.ltx`) calls `reward_stash(true)` three times.
- Consequence: at most one stash instead of up to three (each has its own 50% roll).
- Fix: keep a list of calls; roll once; on a win replace one call with the yellow stash and run the rest unchanged.
- Check: chances 0, complete that quest repeatedly: more than one white stash must be possible.

### 2. Medium: PDA item compensation is treated as quest money (verified in source, `Claude Test` only)
PDA My Tasks2 (`ui_pda_map_tasks.script`), turn-in from the PDA, swaps item rewards in `on_complete` for money paid
through `dialogs.relocate_money`.
- Consequence: that money raises the chance tier, and a yellow result withholds it, so the player loses the item
  reward too, although the MCM text says items are kept.
- Fix: let `xr_effects.pmap_compensate_item` / `pmap_compensate_random_item` pay through outside the capture.
- Check: turn in an item-reward quest from the PDA with chances 100: compensation must be paid.

### 3. Low: enabling the mod in MCM mid-session does not reset the old counter (verified)
The counter is zeroed only on load and on quest completion. With 7+ quests collected while disabled, a stash from a
body can still turn yellow until then.
- Fix: zero it in `on_option_change`.

### 4. Low: a won roll with no free stash box counts as a miss (verified)
It raises the pity bonus and calls `reward_stash` a second time, which logs the engine error again.
- Fix: leave the miss count unchanged in that case.

## Checked and fine (source)
- The yellow marker follows the counter roll (`treasure_manager.set_random_stash`, `is_rare` -> `treasure_searched`).
- `task_callback` chain: engine `callbacks_gameobject`, PDA Taskboard and PDA My Tasks2 wrappers. My Tasks2 wraps on
  `on_game_load`, so it is outside ours and its "stash near the task giver" override still applies to our stash.
- D.O.G.M.A's temporary `relocate_money` swap (outgoing money only).
- WearableDevices sees the counter change in either wrapper order.
- MCM values are read live.

## Coverage gaps
- No in-game run; notification order (money now shows after the quest effects) not seen.
- Quests that pay through dialog actions outside `on_complete` were not searched; they would count as unpaid.
- Descriptive Stash Coordinates' `set_random_stash` wrapper was not read.

## Order of work
1, 2, then 3 and 4 together.
