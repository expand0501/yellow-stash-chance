# Yellow Stash Chance: notes

## Balance numbers (approved by Expand, 2026-12-24)

| Value, all MCM (preset) | Easy | Normal | Hard |
|---|---|---|---|
| `chance_1`: quest money under 4000 or none | 5% | 3% | 2% |
| `chance_2`: 4000-6999 | 10% | 7% | 4% |
| `chance_3`: 7000-10999 | 18% | 12% | 7% |
| `chance_4`: 11000 and more | 25% | 15% | 9% |
| `pity`: added per failed roll | 2% | 1% | 0.5% |

Normal = the defaults of 0.1.x. Fixed: money bounds, at most 11000 kept back (`MAX_HELD`, times the economy factor).

Average number of quests that can give a stash per yellow stash. Simulated with the real 0.1.1 script and the 409 stash quests of
GAMMA 0.9.5.1 (200,000 quests per case, all quests equally often), not measured in game:

| Quests done | Base GAMMA | Easy | Normal | Hard |
|---|---|---|---|---|
| All | 9.1 | 5.4 | 7.9 | 12.0 |
| Repeatable (`tm_dynamic.ltx`) | 9.0 | 6.8 | 9.7 | 14.4 |
| Fetch only | 9.1 | 7.3 | 10.6 | 15.3 |
| Story quest givers | 9.2 | 5.1 | 7.4 | 11.3 |

- Without pity Normal would average 14 quests, so pity is part of the preset. `math.random` rolls whole numbers: +0.5 adds 1 every second miss.
- Fetch quests (143 of 409): `tasks_fetch.script` pays through `CreateTimeEvent` 1 s after completion, after the roll. Lowest
  chance and full pay are intended, the money is for the items handed over (Expand, 2026-12-24). Six more (`title_functor = general_fetch_task`) pay a fixed sum at once
  and are recognised by their item effect since 0.2.1; the simulation above predates that.
- Why the cap: 20 quests can pay over 20,000, the largest up to 66,000, and the best paid ones have the highest chance.
- Quests Rebalance multiplies money by the map (0.7 to 2.0); this moves northern quests into higher tiers. Left as it is.
- Not covered: quests of other mods; whether a yellow stash is worth the money kept back.
