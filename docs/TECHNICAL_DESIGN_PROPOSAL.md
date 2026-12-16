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
- Personal histories and the storm's explanation wait for a collaborative pass. Do not invent them in systems or scenes.
- The current prototype remains in the project as the reference build.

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
| `GameManager` | Title, morning, afternoon, evening, night, epilogue. One event can block the clock. Flags and seen scenes are saved. |
| `InnManager` | The player's gold, food, supplies, and reputation. Purchases, a nightly ledger, Seren's watch, Mirelle's notes, Vesper's prices. |
| `CharacterManager` | Three people, four stats, and a job flag that removes them from evening talk. Vesper's lock is special-cased. |
| `EventManager` / `DialogueManager` | JSON scenes chosen by day, phase, flags, and stats. One shared effect list. |
| `SaveManager` | One slot, version 1. |
| `scripts/ui/` | Presents that day. The title still says the player inherited the inn. |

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

## Reuse unchanged

**Recommendation.** Keep these as they are when the new day is built.

- Godot 4.7, the autoload split, and the rule that the main scene does not own the simulation.
- The phase clock, including "an unanswered scene holds the evening."
- JSON for people, scenes, and tuning. New story should not require a new script for each scene.
- `EventManager` selection: phase, earliest legal day, once-only, conditions, and alternate text when a flag is set.
- `DialogueManager` ordering: earliest unfinished beat, then a quiet fallback.
- `GameEffects` and `Conditions`: gold-style costs, stats, flags, and required or forbidden flags. The effect names can stay even if "gold" stops meaning the player's purse.
- Save and load of a single dictionary. Bump the version when the saved shape changes, so a prototype ledger is refused instead of half-applied.
- The screen shell: day header, scrolling scene, choices, save, load. Replace the sentences. Keep the layout pattern.
- The smoke scene as a harness. Change its expectations in the same pass as the content, not before.

Relationship numbers from 0 to 100 can stay in `CharacterManager`. They are a reusable meter. They are a poor substitute for memory. Flags should carry continuity. Stats can tint how someone speaks. A later scene should not treat a high affection total as if a specific promise was made.

---

## Modify

**Recommendation.**

| System | Keep | Change |
|---|---|---|
| `GameManager` | Day, phase, flags, seen scenes | The afternoon stops being "assign the staff." It becomes the protagonist's choice of how to spend the day. Committing that choice is the current `_commit_afternoon`, without the Mirelle-specific flag. |
| `InnManager` | A small set of household pressures and a night summary | The stocks belong to the innkeeper. The player sees his report and the result of help. They do not buy, set wages, or collect takings. `resolve_night` becomes "what the help and the storm did," not a business close. |
| `CharacterManager` | Stats, presence, save data | "Assigned to a job" becomes "not free." Free means they can be found for talk or a shared task. Away, resting, or already out with the protagonist are the same underlying fact: they cannot also appear in the evening conversation list. Remove the Vesper price exception. |
| Events and dialogue | The JSON shape | Conditions gain the day's activity and whatever the protagonist witnessed. Choices that only make sense because of wilderness experience are extra choices or alternate text, not a separate engine. |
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

## A day, as recommended

Two commitments in the day. That number is a recommendation, chosen so the player cannot help the inn, search the snow, and sit with everyone.

```mermaid
flowchart TD
  morning[Morning: the innkeeper's board]
  choice[Day: two commitments]
  innwork[Help the house]
  outside[Go out, if the storm allows]
  person[Time with someone who is here]
  evening[Evening: whoever is still free]
  night[Night: the innkeeper's result and the storm]

  morning --> choice
  choice --> innwork
  choice --> outside
  choice --> person
  innwork --> evening
  outside --> evening
  person --> evening
  evening --> night
  night --> morning
```

| Phase | What the player does | What they must not do |
|---|---|---|
| Morning | Hear the weather, who has come or gone, and the innkeeper's asks. See his stores as information. | Reallocate his money or decide the inn's policy. |
| Day | Spend both commitments. A task already taken is gone. Someone who goes with the player is not waiting in the evening. | Order the romance leads onto shifts. |
| Evening | Talk with people who are present and unoccupied. Face the day's event, if one is waiting. | Treat a person who was just outside, or who the story has away, as available. |
| Night | Hear what the help changed, what the storm did, and what was left undone. | Receive wages, profit, or ownership. |

Morning is for reading the house. Evening is for people and consequences. That matches the clock you already have, with the afternoon rewritten around the protagonist's hours.

**Unresolved:** two commitments may be too few once the supporting cast exists, or too many for a short week. Seven days is still an open question in [decisions.md](decisions.md).

---

## Light management without ownership

**Recommendation.** The pressure is the innkeeper's problem. The player's lever is time.

He holds three pressures, not a shop:

| Pressure | What it means | How help touches it |
|---|---|---|
| Larder | Whether the house can feed the people the storm has trapped | Provision and kitchen tasks ease it. A gathering trip can ease it only if the weather allows the trip. |
| Fabric | Roof, shutters, heat, stables | Repair tasks ease it. Neglect lets the night report say what failed. |
| Standing | Whether stranded people trust the house | Welcoming travellers, and keeping one's word, moves this. It is not a business reputation. |

The player never sees a buy button. A morning line can say "The larder will not cover another full table." Choosing the larder spends a commitment. The night line says what improved, in his terms: "He marked the stores. There is another day in them."

Greater responsibility is a small set of flags, not a promotion into ownership. **Recommendation:** three steps.

1. He asks for ordinary help. The player may refuse. Refusal has a visible result and does not confiscate the room on the first day.
2. After several kept promises, he offers tasks that affect other people: meet a traveller, walk the stablehand out, carry something for the merchant.
3. He may ask the protagonist's advice on a hard house decision. The advice is a dialogue choice. The following text is what he does. If he disagrees, the scene says so.

That third step is how a management choice stays his. The Wanted Traveller, in the old data, fails this test because the player personally turns a man away or sells his name. A later version would be the innkeeper asking what the protagonist saw, then acting.

**Unresolved:** the starting severity of the three pressures, and whether refusal can ever cost the room. Do not copy the prototype's 46 gold and nightly wages into his sheet. Those numbers were a business.

---

## Time, presence, and relationships

**Recommendation.** One fact drives both the management layer and the conversations: where someone is during the day.

| Situation | Evening |
|---|---|
| They are in the inn, and the player did not take them out | They can be spoken to |
| The player spent a commitment with them, or they went out together | That was the scene. They are not also waiting with a second full conversation unless you later write a short follow-up |
| The story has them away | They are absent. Vesper's disappearances, once you define them, use this. Do not invent the schedule here |
| The player went out alone | People indoors remain available. The player may miss an ask that expired today |

A personal task with Seren, Mirelle, or Vesper is how romance gets hours. It should set a specific flag for what was shared. Raising affection alone is not memory. The writing rules already reject warmth that appears only because a positive line was clicked.

The old rule "a job removes them from the evening" is the right mechanic pointed at the wrong people. Point it at whoever actually left the room.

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

**Morning.** The shutters rattled all night. He says the larder is thin and the stable door is loose. The snow has dropped enough that a careful person could reach the tree line. The stablehand is in the yard. Seren is by the fire. Mirelle is present. Vesper is not, because a story flag you have not written yet says she is away. That absence is a placeholder for the rule, not a plot.

**Day, two commitments.**

1. Brace the stable door with him. Fabric eases. Flag `did_brace_stable`. The stablehand can mention it tonight.
2. Walk with Seren while there is light. She is not free for a second long talk this evening. Flag `did_walk_with_seren`. No confession is attached.

The player did not search the tree line. That gathering task expires. The larder stays thin. He can say so at night without punishing the player as an owner.

**Evening.** Mirelle is free. The stablehand is free. Seren is not offered another scene. If an event is waiting, it plays once, and it can include a fieldcraft choice only because the protagonist is an adventurer, not because they reached the tree line today.

**Night.** He reports the door and the larder. The snow thickens again. Outdoor tasks tomorrow are closed. Nothing in the report explains the storm.

---

## What remains unresolved

- Seren, Mirelle, Vesper, the missing party, and the storm, on purpose.
- How many commitments fit in a day.
- Whether the player sees numeric pressures or only his words.
- How responsibility is measured, and whether refusing him can cost the room.
- Whether loyalty and the quest counter survive.
- Which supporting people and which tasks are in the first migrated week.
- Campaign length.
- Place names and the military order, which are still working names in the narrative direction.

## Not in this step

No new activity code, no edited JSON, no new backstory, and no removal of the prototype week.
