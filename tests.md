# Yellow Stash Chance: tests

Offline: `tools\lua-test.ps1 -Mod yellow-stash-chance`; MCM page logic: `tools\lua-test\mcm_balance_test.lua`.

## In game (none done yet)

Turn on "Debug log" and search the log for `[YSC]`.

1. Load a save: no new errors. The MCM page shows every name and hint in English and Russian.
2. Pick Hard, tick "Custom balance": the sliders appear at once with 2 / 4 / 7 / 9 / 0.5. Untick: they disappear. Apply, reopen: kept.
3. Default, Reset and Discard on the page.
4. Custom balance, all chances 100: complete a paid quest with a stash reward. One yellow stash appears, no money up to 11000 is paid.
5. The same with a fetch quest: yellow stash, money paid in full a second later.
6. All chances and the added chance 0: complete the quest type of step 4. No yellow stash, money paid in full.
7. Save and load after a failed roll: the next `[YSC]` line shows the miss.
