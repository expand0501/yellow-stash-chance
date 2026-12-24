# Yellow Stash Chance: history

## 2026-12-24, 0.2.1, run 20261224-142829 (automatic, not tested by Expand)

Profile `Claude Test`, save `claude_test`, Quark (`AnomalyDX11AVX.exe`), live link to `src\gamedata`. One launch, 4 min.
6 PASS, 1 FAIL, 0 UNCLEAR; no Lua error from the mod.

- PASS `basics`, `yellow`, `white`, `fetch`, `disabled`, `mcm_page` (48 checks). Economy factor 1.25: 8000 -> 0 paid with a yellow stash,
  30000 -> 23750 of 37500 paid. `esc_3_16_military_trader_task_1` paid 6950 in full, `esc_m_trader_task_3` paid a second later.
- FAIL `saveload` (`miss_after_load`, `miss_used`): test bug, verified. The file `claude_autotest` kept its time of 11:15, so nothing was
  saved and an older save was loaded; cause is Hardcore Saves (inference: other suites switch it off for the same reason). Runner fixed.
- During the run another session changed Psy Stress Remake files (14:29:24); no effect on these checks seen.
- Rerun of `saveload` with the fixed runner, run 20261224-143503 (same setup, 2 min): PASS, 5 checks. The save file was written
  (14:37:04), 7 misses were kept over the load and used by the next roll. Switching Hardcore Saves off was the only change.
- Untested: real clicks in MCM, handing in through the dialog or the PDA, base GAMMA profile.
