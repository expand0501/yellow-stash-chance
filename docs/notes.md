# Yellow Stash Chance: notes

## Balance numbers of 1.1.0 (approved by Expand, 2026-12-24)

| Value, all MCM (preset) | Easy | Normal | Hard |
|---|---|---|---|
| `chance_1`: quest money under 4000 or none | 4% | 2% | 1% |
| `chance_2`: 4000-6999 | 8% | 5% | 3% |
| `chance_3`: 7000-10999 | 14% | 9% | 5% |
| `chance_4`: 11000 and more | 20% | 12% | 7% |
| `pity`: added per failed roll | 1% | 0.5% | 0.25% |
| `goodwill`: highest goodwill bonus | 7% | 5% | 3% |

Fixed: full bonus at 2000 goodwill (`FULL_GOODWILL`), linear from 0. With `miss_by_size` a failed fetch quest counts 0.5, an
11000+ quest 2, all others 1 (also quests under 4000 that are not fetch quests).

Average number of quests that can give a stash per yellow stash (Easy / Normal / Hard), `miss_by_size` on. Simulated from
the quest files of `reference\` (373 stash quests, all equally often, 200,000 per case), not measured in game. The same model
gives 5.7 / 8.2 / 12.2 for 1.0.0, close to the older simulation below (5.4 / 7.9 / 12.0):

| Quests done | 0 goodwill | 1000 | 2000 and more |
|---|---|---|---|
| All | 7.8 / 11.8 / 18.1 | 6.4 / 9.6 / 15.0 | 5.4 / 8.0 / 12.7 |
| Repeatable (`tm_dynamic.ltx`) | 10.2 / 15.7 / 23.8 | 8.0 / 12.1 / 18.8 | 6.5 / 9.7 / 15.4 |
| Fetch only | 12.2 / 19.1 / 29.0 | 9.2 / 14.0 / 21.9 | 7.3 / 10.9 / 17.4 |
| Story quest givers | 7.0 / 10.5 / 16.3 | 5.8 / 8.7 / 13.7 | 5.0 / 7.4 / 11.7 |

Quests mostly give 50 goodwill (times the economy setting), so 2000 is about 40 quests for one faction. Rejected by Expand:
a guaranteed yellow stash on reaching 2000 goodwill.

## Balance numbers of 0.2.0 to 1.0.0 (approved by Expand, 2026-12-24; replaced)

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
