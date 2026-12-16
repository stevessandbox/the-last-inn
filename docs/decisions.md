# Decisions

Living record for The Last Inn. Approved narrative premise, characters, and writing rules are in [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md). That direction supersedes the heir-and-manager premise in [game-design.md](game-design.md). The migration of the current build is tracked in [MIGRATION_PLAN.md](MIGRATION_PLAN.md).

## Approved narrative direction

- The player is a stranded adventurer. The innkeeper takes them in and offers lodging in exchange for help. They are not the owner, and they are not only a passing guest. They become a useful member of the household as they earn trust.
- The innkeeper remains responsible for finances, provisions, repairs, and operations. The protagonist assists and can earn greater responsibility. They never control the inn's economy directly.
- The day's help, any trip outside, and time with people compete for the same hours. The protagonist's wilderness experience can matter in events.
- The day keeps morning, afternoon, evening, and night, in that order. Morning is the start of the day and can hold quiet talk. Afternoon is the main block of activity. Evening is the return, the meal, and significant scenes. Night is occasional, for moments that need the late hour, and stays rare. These uses are not a rigid script. Slot counts, household numbers, and whether an empty night is skipped are recommendations in [TECHNICAL_DESIGN_PROPOSAL.md](TECHNICAL_DESIGN_PROPOSAL.md).
- Seren, Mirelle, and Vesper keep their names. Seren is the scholar, Mirelle is the exiled knight, and Vesper is the outlaw with an undisclosed past.
- The narrative direction uses she/her for all three.
- Romance stays adult and non-explicit.
- Prototype dialogue, events, and character summaries are not canon where they contradict that direction. They stay in the project until a later writing pass replaces them.

## Approved for the foundation

- Godot 4.7, GDScript, Windows PC, Forward+ renderer.
- Gameplay rules live in autoload managers. `scenes/main.tscn` only presents them.
- Characters, events, dialogue, and economy numbers live in `data/*.json`. New content should not require a new script.
- Events and dialogue share one effect list: gold, food, supplies, reputation, affection, trust, loyalty, quest, the same three stats applied to everyone, flags, and repair.
- Relationship stats are integers from 0 to 100.
- A character assigned to work is not available for evening conversation.
- The prototype campaign is 7 days, the short end of the 7–10 day target.
- There is no hard game over. A bad week still reaches the epilogue, and the ledger says so.
- Romantic content in this build is conversation only. It stays inside the design document: no explicit sexual activity, description, or imagery.
- One save slot: `user://save.json`.

## Provisional systems

These are implemented so the week can be played. They are not locked.

| Choice | Current behaviour |
|---|---|
| Starting stores | 46 gold, 8 food, 5 supplies, reputation 28 |
| Each night | Upkeep 3 food, wages 6 gold, 12 gold of custom if the larder holds |
| Neglect | Reputation falls by 2 if the inn was not repaired that day |
| Seren | If she is not on watch, nights where `(day * 37) % 100 < 40` steal up to 8 gold. Days 1, 3, and 6 of the prototype week qualify |
| Mirelle | Assigning her sets `mirelle_notes` before the evening event is chosen, so her work can change tonight's text. She also adds 2 reputation at night |
| Vesper | While assigned, gold prices are 25% lower (integer math). Buying at that price commits her until night |
| Pronouns | The running text uses she/her. The narrative direction now approves she/her for Seren, Mirelle, and Vesper |

The cast in `data/characters.json`, the six events, and the dialogue beats are the Milestone 1 prototype of the retired premise. They are not the approved story. See [MIGRATION_PLAN.md](MIGRATION_PLAN.md).

## Outstanding questions

1. Keep a seven-day prototype clock, or retune the length once the new arcs exist?
2. Which recommended parts of the activity proposal should be adopted: how many afternoon activities fit in a day, whether morning talk spends one, whether the player sees the innkeeper's numbers, how responsibility is earned, and whether a day with no night scene skips that period?
3. Which parts of the innkeeper, merchant, stablehand, cat, and returning adventurers belong in the first playable story?
4. The personal histories and the storm's cause are still unresolved inside the narrative direction. Do not fill them in code or dialogue until they are decided.
5. Which art tools and licenses will be used, and what will the Steam AI disclosure say?
6. Final romance illustrations remain later work, inside the non-explicit boundary.
