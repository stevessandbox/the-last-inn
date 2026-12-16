# The Last Inn

A dark-fantasy romance about people sheltering at an isolated inn during a storm that is not entirely natural. The approved story direction is [docs/NARRATIVE_DIRECTION.md](docs/NARRATIVE_DIRECTION.md). The innkeeper-and-helper role, and a proposal for the day's work, are in [docs/decisions.md](docs/decisions.md) and [docs/TECHNICAL_DESIGN_PROPOSAL.md](docs/TECHNICAL_DESIGN_PROPOSAL.md). How the current build moves off the old premise is in [docs/MIGRATION_PLAN.md](docs/MIGRATION_PLAN.md).

The playable build is still the Milestone 1 prototype: the player inherits the inn, and Seren, Mirelle, and Vesper still have their original roles. That story is retained in data until it is replaced. It is not the approved premise. There are no illustrations yet.

## Run

Open the folder in **Godot 4.7** and press Play. The window is 1280×720.

In the prototype, the day moves from morning planning, to afternoon work, to evening conversation, to a night report. Anyone assigned to work cannot be spoken to that evening. Those jobs belong to the retired premise: Seren watches the yard, Mirelle's investigation can change the evening's event, and Vesper lowers prices.

Save and load use a single ledger.

## Content

| Path | What it holds |
|---|---|
| `data/balance.json` | Starting stores, prices, nightly upkeep |
| `data/characters.json` | Seren, Mirelle, Vesper |
| `data/events.json` | Situations and their consequences |
| `data/dialogue.json` | Personal conversations |
| `scripts/managers/` | Rules, with no interface code |
| `scripts/ui/` | The screen that presents those rules |

Adding an event or a conversation means editing JSON. Effects share one format (`gold`, `trust`, `flag`, and the rest documented on `GameEffects`).

## Check

With the Godot console binary:

```text
Godot_v4.7.2-stable_win64_console.exe --headless --path . res://scenes/smoke_test.tscn
```

A passing run prints `SMOKE OK`. It plays the week, saves and loads, and walks the interface through an evening choice.
