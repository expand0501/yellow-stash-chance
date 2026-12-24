# Changelog

## 1.1.2

- Fixed: with the economy factor 1.1, a quest that paid exactly 4000, 7000 or 11000 (before the factor) used the next lower chance.
- Fixed: with the economy factor 0.9, a yellow stash could leave 1 RU of an 11000 reward, and the quest giver's message
  then said that only part of the money was replaced.

## 1.1.1

- Fixed: the goodwill bonus and the quest giver's message now work when the giver belongs to a squad, as most quest
  givers do.

## 1.1.0

- Goodwill with the quest giver's faction raises the chance: up to +7 / +5 / +3 % (Easy / Normal / Hard) at 2000 goodwill.
- Lower base chances and a smaller increase per failed roll: with 2000 goodwill yellow stashes come about as often as
  before, with less goodwill they are rarer.
- A failed roll on a fetch quest adds half the increase, on a quest that pays 11000 or more double (MCM, on).
- The quest giver writes to your PDA when you get a yellow stash, and says if it replaces your money (MCM, on).
- With "Custom balance" on, your own sliders stay as they are; the new goodwill slider starts at 5 %.

## 1.0.0

- First public release.

## 0.2.1

- Six fetch quests that pay a fixed sum at once now count as fetch quests: lowest chance, money paid in full.
- A winning roll tries a second time if the game picks a stash box that no longer exists.
- A quest completed while another one is completing keeps its money separate.

## 0.2.0

- New balance preset in MCM: Easy, Normal (the old defaults, still the default) and Hard.
- The chance sliders are hidden behind "Custom balance". Sliders you changed before stop counting until you turn it on.
- A yellow stash costs at most 11000 of the quest's money (times the economy difficulty factor), not the whole payment.

## 0.1.1

- Quests with several stash rewards (Snitch) keep all of them; at most one turns yellow.
- PDA My Tasks2 item compensation is always paid and not counted as quest money.
- Enabling the mod in MCM resets the old quest counter at once.
- A winning roll with no free stash box no longer counts as a miss.

## 0.1.0

- First version: yellow stash chance on completed quests, by quest money; MCM settings.
