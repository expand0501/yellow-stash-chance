# Yellow Stash Chance: tests

Offline: `tools\lua-test.ps1 -Mod yellow-stash-chance`; MCM page logic: `tools\lua-test\mcm_balance_test.lua`.

Automatic in game: `tools\autotest\run.ps1 -Suite ysc` (scenarios: `tools\autotest\suites\ysc.md`; results: `docs\history.md`).
It covers steps 4 to 8 below (not how the message looks), and that the MCM page opens and redraws. For Expand: steps 1 to 3 with real clicks.

## In game (by hand: none done yet)

Turn on "Debug log" and search the log for `[YSC]`.

1. Load a save: no new errors. The MCM page shows every name and hint in English and Russian.
2. Pick Hard, tick "Custom balance": the sliders appear at once with 1 / 3 / 5 / 7 / 0.25 / 3. Untick: they disappear. Apply, reopen: kept.
3. Default, Reset and Discard on the page.
4. Custom balance, all chances 100: complete a paid quest with a stash reward. One yellow stash appears, no money up to 11000 is paid.
5. The same with a fetch quest: yellow stash, money paid in full a second later.
   Also hand in one of the fixed-pay fetch quests (e.g. `esc_3_16_military_trader_task_1`, 15-20 patches):
   yellow stash, money paid in full.
6. All chances and the added chance 0: complete the quest type of step 4. No yellow stash, money paid in full.
7. Save and load after a failed roll: the next `[YSC]` line shows the miss.
8. Custom balance, all chances 100: complete a paid quest for a living quest giver. A few seconds later their PDA message
   comes with the right name and portrait, and says whether the money was replaced. The `[YSC]` line names their faction and goodwill.
