# The Last Inn

A dark-fantasy romance about people sheltering at an isolated inn during a storm that is not entirely natural. The approved story direction is [docs/NARRATIVE_DIRECTION.md](docs/NARRATIVE_DIRECTION.md). The innkeeper-and-helper role, and a proposal for the day's work, are in [docs/decisions.md](docs/decisions.md) and [docs/TECHNICAL_DESIGN_PROPOSAL.md](docs/TECHNICAL_DESIGN_PROPOSAL.md). How the current build moves off the old premise is in [docs/MIGRATION_PLAN.md](docs/MIGRATION_PLAN.md).

The start screen now follows the approved premise: a stranded adventurer, taken in by the innkeeper, among other travellers. The rest of the playable week is still the Milestone 1 prototype. Seren, Mirelle, and Vesper still have their original roles, and the player still spends the inn's gold, food, and supplies. That story is retained in data until it is replaced. It is not the approved premise. There are no illustrations yet.

## Run

Open the folder in **Godot 4.7** and press Play. The design viewport is 1280×720. The development window opens at 1760×990, windowed and resizable, and the interface scales with the window. That size is for testing. It is not the finished game's resolution.

The approved day keeps those four periods. Morning starts the day, afternoon is the main work, evening is the shared return, and night is reserved for rare late scenes. The prototype still uses them as a ledger and a shop. Seren, Mirelle, and Vesper keep their own routines from the retired premise: she watches the yard, she investigates, she arranges trade. The player does not assign that work, and can still go and speak to them. The sentences that describe where they are are prototype copy, not approved story.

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
