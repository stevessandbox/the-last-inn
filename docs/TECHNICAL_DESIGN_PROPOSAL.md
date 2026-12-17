# Technical design proposal

**Status:** Proposal, except where a section is marked **Approved**.
**Does not:** change scripts, data, or dialogue. The Milestone 1 prototype stays playable.

Approved story roles stay in [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md). This file does not decide Seren's ritual, Mirelle's exile, Vesper's past, or the cause of the storm.

Labels used below:

| Label | Meaning |
|---|---|
| Approved | Stated as the gameplay direction for this step |
| Recommendation | A structure that fits the current code. Not adopted until you say so |
| Unresolved | Still needs a creative or design decision |

---

## Approved

- The protagonist is an adventurer, separated from their own party by a snowstorm, and taken in by the innkeeper.
- Lodging is offered in exchange for help. They are not the owner. They are also not only passing through. Useful work and trust make them part of the household.
- The innkeeper remains responsible for finances, provisions, repairs, and operations. The protagonist assists, and greater responsibility is earned. They do not control the economy.
- Helping the inn, going outside when the weather allows, and spending time with people compete for the same time.
- Wilderness experience and familiarity with danger can matter in events.
- Each day keeps four periods: morning, afternoon, evening, and night. Their intended uses are below. They are not rigid. A scene belongs in the period where it makes sense.
- Personal histories and the storm's explanation wait for a collaborative pass. Do not invent them in systems or scenes.
- The current prototype remains in the project as the reference build.

### Intended use of each period

| Period | Intended use |
|---|---|
| Morning | Waking, breakfast, the start of the day. Quiet conversations. Preparing, or helping with morning routines. |
| Afternoon | The main stretch of activity: inn work, gathering, exploration, personal errands, and time with people who are available. |
| Evening | Coming back in. Shared meals, the common room, relationship scenes, and significant story events. |
| Night | Occasional. Used when being awake late matters: an unusual encounter, an intimate conversation, insomnia, a noise, a supernatural occurrence. Rare enough to stay meaningful. |

Also approved as principles, not as a slot count or a formula:

- An activity or conversation is tied to a period.
- A person need not be present in every period. Routines and circumstances can decide when they are met.
- Some events start on their own when their conditions are true. Others wait for the player to choose them.
- A period does not have to demand a decision, and it does not have to spend an activity.
- Some scenes exist only at one time of day.
- A story event can interrupt or reshape the ordinary routine.
- The passing day is the pace for relationships, personal stories, and the mystery.

The kinds of help to draw from, as named for this direction:

- Organising and replenishing provisions.
- Repairs and maintenance.
- Welcoming and helping travellers.
- Kitchen and household duties.
- Gathering supplies when the weather permits.
- Helping residents with personal tasks.
- Assisting the stablehand with the missing horses.
- Helping the wandering merchant with unusual requests.

Which of those exist on a given day, and what they cost, is not approved. The stablehand's horses are a known worry from the narrative direction. What happened to them is unresolved.

---

## How the current build maps

The prototype already separates rules from the screen. These are the pieces a later implementation would touch. None of this is a change yet.

| Piece | What it does now |
|---|---|
| `GameManager` | Title, then morning, afternoon, evening, and night, in that order, every day, then an epilogue. Leaving evening always resolves the ledger and enters night. One unresolved event blocks leaving afternoon or evening. Morning and night never select an event. Flags and seen scenes are saved. |
| `InnManager` | The player's gold, food, supplies, and reputation. Purchases, a nightly ledger, Seren's watch, Mirelle's notes, Vesper's prices. |
| `CharacterManager` | Three people, four stats, and a job flag that removes them from evening talk. Vesper's lock is special-cased. |
| `EventManager` / `DialogueManager` | JSON scenes chosen by day, phase, flags, and stats. One shared effect list. |
| `SaveManager` | One slot, version 1. |
| `scripts/ui/` | The menu and a new game present the first three days. The old week is still in the project, off the menu, and still speaks as if the player keeps the inn. |

```mermaid
flowchart TD
  clock[GameManager day and phase]
  inn[InnManager household state]
  people[CharacterManager presence and stats]
  scenes[EventManager and DialogueManager]
  effects[GameEffects and flags]
  screen[Main scene]

  clock --> inn
  clock --> people
  clock --> scenes
  scenes --> effects
  effects --> inn
  effects --> people
  clock --> screen
  inn --> screen
  people --> screen
  scenes --> screen
```

---

## What the four periods do today

**Existing.** `GameManager.advance` is a fixed walk. Nothing here is a proposal.

```mermaid
flowchart LR
  morning[Morning] --> afternoon[Afternoon]
  afternoon --> evening[Evening]
  evening --> night[Night]
  night --> morning
```

| Period | What the prototype actually does |
|---|---|
| Morning | Shows the stores, yesterday's report if any, and the household. One button, "Open the doors." No event is selected. No conversation is required. |
| Afternoon | Purchases and repairs, which are the player's own errands. Seren, Mirelle, and Vesper are already on their own routines. They can be approached. An afternoon event, if one is waiting, must be answered before the clock moves. Leaving the phase runs `_commit_afternoon`, which sets `mirelle_notes` when Mirelle is still investigating. |
| Evening | Talks, including with someone who was occupied earlier. An evening event must be answered. The button is "End the night's business." Choosing it calls `resolve_night` before the night screen appears. |
| Night | Always happens. It shows the ledger: income, wages, food, the watch, the beam. The next button starts the next morning, clears the day's routines, and clears Vesper's price lock. On the last day it opens the epilogue instead. |

Events in `data/events.json` are tagged `afternoon` or `evening` only. `_refresh_event` ignores morning and night. Dialogue has a `min_day` and no period. A conversation can be opened in the afternoon or the evening, including while that person is occupied. Approaching them does not cancel the routine.

The clock, the order, and the rule that an unanswered scene holds the period are the parts to build on. The night screen as a compulsory business close is the part that fights the new night.

## Reuse unchanged

**Approved:** keep the four period names and their order. The rest of this list is a **recommendation** for what else to keep when the day is rebuilt.

- Godot 4.7, the autoload split, and the rule that the main scene does not own the simulation.
- The phase values `MORNING`, `AFTERNOON`, `EVENING`, and `NIGHT`, and the rule that an unanswered scene holds the current period.
- JSON for people, scenes, and tuning. New story should not require a new script for each scene.
- `EventManager` selection: phase, earliest legal day, once-only, conditions, and alternate text when a flag is set.
- `DialogueManager` ordering: earliest unfinished beat, then a quiet fallback.
- `GameEffects` and `Conditions`: gold-style costs, stats, flags, and required or forbidden flags. The effect names can stay even if "gold" stops meaning the player's purse.
- Save and load of a single dictionary. Bump the version when the saved shape changes, so a prototype ledger is refused instead of half-applied.
- The screen shell: the scene fills the window. Dialogue, choices, and activities sit in a translucent panel along the bottom, and that panel grows only as tall as the current text needs. The window lays out in its own pixels rather than magnifying a 720p canvas. Replace the sentences.
- The smoke scene as a harness. Change its expectations in the same pass as the content, not before.

Relationship numbers from 0 to 100 can stay in `CharacterManager`. They are a reusable meter. They are a poor substitute for memory. Flags should carry continuity. Stats can tint how someone speaks. A later scene should not treat a high affection total as if a specific promise was made.

---

## Modify

**Recommendation.**

| System | Keep | Change |
|---|---|---|
| `GameManager` | The four-phase walk, flags, seen scenes, and the hold while a scene is unanswered | Afternoon is where limited activities are chosen, not where the staff are assigned. Morning and evening can pass with conversation or with none. Night is entered only when a night scene qualifies. `_commit_afternoon` stops being the Mirelle flag. Household results are applied when the ordinary day closes, including on days that skip the night screen. |
| `InnManager` | A small set of household pressures and a closing note | The stocks belong to the innkeeper. The player does not buy, set wages, or collect takings. The closing note is not a compulsory night scene. |
| `CharacterManager` | Stats, presence, save data | "Assigned this afternoon" becomes "present or not in this period." Someone can be free at breakfast and gone after noon. Remove the Vesper price exception. |
| Events and dialogue | The JSON shape, including `phase` on events | Scenes name a period. Dialogue gains a period instead of appearing only in the evening. Automatic scenes are selected as they are now. Player-started scenes are choices inside a period and do not all have to exist. A story scene can block the usual button, which already interrupts the routine. |
| UI copy | Controls | The innkeeper's name is on the stores. Buttons ask the player to help or to go, not to purchase for a strongbox they own. |
| Epilogue | A closing screen fed by flags | Prototype sentences about the old ledger and the old plot are replaced when the new ending exists. The screen stays. |

Supporting people can use the same character records if each record has a role the UI understands: romance lead, household, visitor, animal. **Recommendation:** one roster, not a second manager. The cat needs no affection track. A single trust value, or only flags, is enough until you decide otherwise. That part is unresolved.

---

## Retire from the live rules

**Recommendation.** Leave the code in the repository until the replacement is in the same change. Do not delete the prototype data.

- The player spending gold, buying crates, and paying wages.
- Guest income and reputation as the inn's business standing.
- Seren's theft roll, Mirelle's investigation bonus, and Vesper's discount and lock. Those are the old roles written into `InnManager` and `CharacterManager`.
- The player ordering Seren, Mirelle, or Vesper to work. Help offered to them is something they can accept. The innkeeper is the one who asks the protagonist to work.
- Any UI sentence that calls the protagonist the heir or the keeper.

`data/characters.json`, `data/events.json`, and `data/dialogue.json` stay on disk as the old week. A new playable story should be new data, switched on when you are ready, not a destructive edit of the only copy.

---

## How the four periods carry the new day

**Approved** uses are in the table near the top. This section is the **recommendation** for fitting them to `GameManager` without collapsing the day into one activity menu.

```mermaid
flowchart TD
  morning[Morning: often no spend]
  afternoon[Afternoon: the activity choices]
  evening[Evening: return, meal, scenes]
  check{A night scene qualifies?}
  night[Night: that scene only]
  next[Next morning]

  morning --> afternoon --> evening --> check
  check -->|yes| night --> next
  check -->|no| next
```

| Period | Recommendation |
|---|---|
| Morning | Breakfast and who is up. Quiet talk is offered, not required. The innkeeper can name what the house needs. Leaving morning spends no activity. His stores, if shown, are information. |
| Afternoon | The period that spends a limited number of activities. Help, gathering, exploration, errands, and time with someone who is free all compete here. Two activities is the suggested cap. |
| Evening | Coming back, the meal, the common room. Relationship scenes and story events live here. Someone who went out is listed only if the scene brings them back. An unanswered story event still holds the clock. |
| Night | No empty night. After evening, enter night only when a scene with phase `night` matches, and hold until it is answered. Otherwise go on to morning. Household results still resolve on that boundary so later lines can use them. Those results are not a night scene. |

A story event interrupts by using the hold that already exists: the usual continue button waits. **Recommendation:** an event may also clear unspent afternoon activities, or move the clock to its own period, when its data says the routine breaks. That stronger interrupt would be new. The hold itself is the current `can_advance` check, extended so morning and night can host a scene too.

Automatic events stay on `EventManager.pick_for_phase`. Player-started ones are buttons inside the period. A period with neither still has a way forward. Morning will often be that kind of period. Night will usually not occur.

**Unresolved:** whether two afternoon activities is the right cap, and whether a quiet morning conversation should ever count as one of them. Seven days is still open in [decisions.md](decisions.md).

---

## Light management without ownership

**Recommendation.** The pressure is the innkeeper's problem. The player's lever is time.

He holds three pressures, not a shop:

| Pressure | What it means | How help touches it |
|---|---|---|
| Larder | Whether the house can feed the people the storm has trapped | Provision and kitchen tasks ease it. A gathering trip can ease it only if the weather allows the trip. |
| Fabric | Roof, shutters, heat, stables | Repair tasks ease it. Neglect is mentioned when the ordinary day closes, not as a nightly cutscene. |
| Standing | Whether stranded people trust the house | Welcoming travellers, and keeping one's word, moves this. It is not a business reputation. |

The player never sees a buy button. A morning line can say "The larder will not cover another full table." Choosing the larder spends an afternoon activity. What changed is said when the ordinary day closes, in his terms: "He marked the stores. There is another day in them." **Recommendation:** that sentence belongs to the end of evening, or to the next morning, not to a night scene that plays every day.

Greater responsibility is a small set of flags, not a promotion into ownership. **Recommendation:** three steps.

1. He asks for ordinary help. The player may refuse. Refusal has a visible result and does not confiscate the room on the first day.
2. After several kept promises, he offers tasks that affect other people: meet a traveller, walk the stablehand out, carry something for the merchant.
3. He may ask the protagonist's advice on a hard house decision. The advice is a dialogue choice. The following text is what he does. If he disagrees, the scene says so.

That third step is how a management choice stays his. The Wanted Traveller, in the old data, fails this test because the player personally turns a man away or sells his name. A later version would be the innkeeper asking what the protagonist saw, then acting.

**Unresolved:** the starting severity of the three pressures, and whether refusal can ever cost the room. Do not copy the prototype's 46 gold and nightly wages into his sheet. Those numbers were a business.

---

## Time, presence, and relationships

**Recommendation.** Presence is recorded per period. The prototype records one job for the whole afternoon and then hides that person for the entire evening. The new rule is narrower: a person is encounterable only in periods their situation allows, and only if the current scene has not already taken them elsewhere.

| Situation | Effect |
|---|---|
| Their routine includes this period, and nothing has pulled them away | They can be met |
| The player is out with them this afternoon | That outing is the afternoon scene. Evening depends on whether the writing brings them back for the meal. Do not assume either result |
| The story has them away for a span of days | They are missing from every period in that span. Vesper's absences, once defined, use this. Do not invent the calendar here |
| This period is not part of their day | They are simply not encountered. No excuse line is required |

Morning can be the only time someone is quiet enough to talk. Evening can be the only time the room is shared. A night scene lists only people the scene itself keeps awake. Nobody needs a line in all four periods.

A personal task with Seren, Mirelle, or Vesper is how romance gets hours. It should set a specific flag for what was shared. Raising affection alone is not memory. The writing rules already reject warmth that appears only because a positive line was clicked.

The prototype rule "a job removes them from the evening" is the presence check, pointed at one period and at the wrong jobs. Point it at each period, and only at people who are actually elsewhere.

Helping the inn does not automatically impress the romance leads. A kept promise to the innkeeper can set `helped_larder` or `braced_the_shutters`. A later scene may mention it if that character would have seen it. If they would not have seen it, the flag stays unused until someone who was there can speak.

---

## The adventuring background

**Approved:** survival skills, wilderness experience, and comfort with danger can matter.

**Recommendation.** Do not add a skill sheet. The background is a permanent flag, `fieldcraft`, set at the start because the protagonist is an adventurer. Individual events offer an extra choice or a safer outcome when that flag is present, and when the player actually spent a commitment outside or on a dangerous task.

Examples of the pattern, not of plot:

- A gathering task is available only when the morning says the storm has eased enough to leave the door. `fieldcraft` does not cancel the storm. It means the protagonist is competent if they choose to go.
- An evening event can include a choice such as "You know how to read a drift" only if they went out, or only if `fieldcraft` is set. The other choices remain for a player who stayed in.
- Finding the lost party, and the stablehand's horses, are exploration activities. They compete with the innkeeper's asks. Their results are flags (`searched_the_north_track`, `helped_the_stablehand`). What those searches find is unresolved and must stay unresolved in data until you write it.

The three adventurers who return from the storm are a different group from the protagonist's missing party. Exploration news can come from either. The conditions should use different flags so a rumour from the returning trio is not stored as news of the protagonist's friends.

---

## Flags and continuity

**Recommendation.** Keep the effect list. Use it more strictly than the prototype did.

Every meaningful choice writes a flag named for the fact, not for the mood:

- `knows_` for something the player was told.
- `did_` for something the player did.
- `saw_` for something witnessed.
- `promise_` for a specific assurance.

A follow-up scene requires the flag, or its text changes with `text_if`, which already exists. If no later scene reads the flag, the choice is not ready to ship. That is the continuity rule from the narrative direction, enforced by the data rather than by memory.

Stats still move when a moment is warmer or colder. They do not unlock a confession by themselves if the confession depends on a particular trust. Vesper's route, when it is written, should key off repeated `did_` and `promise_` flags. A single high affection value is the grind the direction rejects. **Unresolved:** whether loyalty and the quest counter remain, or whether presence-and-flags replace the quest counter. Do not add a new stat in advance of that decision.

Distinguish, in the data you eventually write:

- what is true,
- what the character believes,
- what they are willing to say,
- what the player has been shown.

The engine does not need four new databases. `knows_` flags are the player's column. The other three stay in the writing notes until a scene needs them. Do not fill those notes with invented history.

Prototype saves are version 1 and contain the old jobs and stocks. **Recommendation:** version 2 when the household model changes. Old saves fail with the existing "different version" message.

---

## Supporting cast, exploration, and the mystery

**Recommendation.** They are records, activities, and events. They do not need new managers.

| Person or thread | Fit |
|---|---|
| Innkeeper | A household character who owns the pressures and speaks the morning board. Not romanceable. His trust gates responsibility, using the same stat or a flag. Unresolved which. |
| Stablehand | A household character. The missing horses are an exploration activity he can ask for. He is a young adult. |
| Merchant | A visitor who is sometimes present. His requests are activities. Objects he sells can be flags or a short list on his record, not a second inventory system. What the objects mean is unresolved. |
| Cat | A presence with flags (`cat_trusts`, `cat_avoided_the_room`). No need for gold or loyalty. Any tie to the mystery stays unmarked until you decide it. |
| Returning adventurers | One dialogue source at first, as the narrative direction allows, with an id such as `trail_party`. They set rumour flags. They are not the protagonist's companions. |
| Protagonist's party | Flags only, until someone is found or news arrives. No roster entries for people who are not at the inn. |
| Storm | A pressure or a daily weather value on `InnManager`: closed, difficult, or open enough to leave. It gates outdoor activities. Strange events are ordinary events whose text stays uncertain. Do not add a mystery solver. |
| Locked room, footsteps, lights | Event ids with `text_if`. Early text reports them. Later text can add a detail only after a `saw_` or `knows_` flag. The underlying cause is not a field in the save. |

Exploration is not a map. It is an outdoor commitment that sets flags and may queue an evening scene through the conditions `EventManager` already checks. A later project can add places if you want them. **Recommendation:** do not add them for the first migrated week.

---

## The innkeeper's authority, on screen and in the rules

**Recommendation.** If a function would let the player deduct his gold, it should not be on the player's command path.

- Morning copy is "He needs" or "He asks," never "Buy" or "Your strongbox."
- Help calls a narrow function, in spirit `note_help(task_id)`, which adjusts his pressures inside limits he already has. It does not open an account.
- Shelter, punishment, prices, and who must leave are his scenes. The player may be asked. The result line names him as the one who acts.
- Responsibility flags add asks. They do not add a wages screen or a reputation he is farming for the player.
- Romance leads do not stand in for department heads. Seren is not the research department, Mirelle is not the guard roster, and Vesper is not the purchasing desk.

The prototype fails this in `InnManager.purchase`, the afternoon shop, and the events where the player disposes of a traveller, a beam, a grain deal, or a person in the fog. Those scenes can be mined later for dilemmas. They cannot be mined for who holds the decision.

---

## Example day

**Recommendation only.** Names of tasks are illustrations of the clock. They are not approved scenes, and they do not reveal anyone's past or the storm.

**Morning.** Breakfast. The shutters rattled. He says the larder is thin and the stable door is loose, and that the snow has eased enough to reach the tree line. Seren is by the fire and can be spoken with. That talk spends no afternoon activity. Vesper is not at the table, because a story flag you have not written yet says she is away. That absence illustrates the presence rule. It is not a plot.

**Afternoon, two activities.**

1. Brace the stable door with the innkeeper. Fabric eases. Flag `did_brace_stable`.
2. Go out with the stablehand only as far as the yard. Flag `did_help_stablehand`. No discovery about the horses is attached.

The tree line is left for another day. The larder stays thin.

**Evening.** People who are back share the room. Mirelle can be spoken with. A story event, if one is waiting, has to be answered before sleep. He can mention the door and the larder here. The snow thickens. Tomorrow's outdoor tasks close. Nothing explains the storm.

**Night.** No night scene qualifies, so the period does not appear. The next morning begins.

A later night, under the same rules, would be one scene only: a sound, someone awake, or a moment that needs the dark. It would not repeat the larder report.

---

## What remains unresolved

- Seren, Mirelle, Vesper, the missing party, and the storm, on purpose.
- How many afternoon activities fit in a day, whether a morning conversation ever spends one, and whether a day with no night scene skips that period.
- Whether the player sees numeric pressures or only his words.
- How responsibility is measured, and whether refusing him can cost the room.
- Whether loyalty and the quest counter survive.
- Which supporting people and which tasks are in the first migrated week.
- Campaign length.
- Place names and the military order, which are still working names in the narrative direction.

## Not in this step

No new activity code, no edited JSON, no new backstory, and no removal of the prototype week.
