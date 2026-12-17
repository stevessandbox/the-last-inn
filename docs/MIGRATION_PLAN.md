# Migration plan

The approved story is [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md). The playable build still implements the 0.1 heir premise. This plan says what conflicts, what can stay, and what must be decided before anyone rewrites dialogue.

Nothing in `data/` or `scripts/` is deleted by this plan. Prototype scenes stay until a replacement exists. They are not canon.

## What changed in the premise

| | 0.1 prototype | Approved direction |
|---|---|---|
| Player | Inherits the inn and runs it | An adventurer, separated from their own party by a snowstorm, taken in by the innkeeper |
| Reason to stay | Keep the house solvent | Find the companions, then decide whether to leave when the storm breaks |
| Place | A deteriorating frontier in rain and fog | A mountain inn in a storm that lasts too long and is not entirely natural |
| Heart of the game | Survival, then relationships | Relationships, personal stories, and a supernatural mystery that supports them |
| Seren | Fallen knight, protection | Scholar, looking for knowledge that might cure her mother |
| Mirelle | Forbidden scholar, knowledge | Exiled knight, expelled for protecting enemy civilians |
| Vesper | Smuggler and broker, commerce | Outlaw with a withheld past, the slowest romance |
| Other people | None | Innkeeper, wandering merchant, stablehand, cat, and a separate group of three adventurers |

The names Seren, Mirelle, and Vesper stay. Their histories do not transfer with the names. The knight's moral problem and the scholar's hunger for answers moved to different people and were rewritten. They are not a rename of the old files.

The player's lost companions and the three adventurers who return from the storm are different groups. Do not merge them.

## Conflicts to leave in place until a writing pass

### Player as owner

The title screen has been rewritten, and a new game now plays the first three days instead of the heir week. The old events and dialogue are still in `data/` and still run if `new_legacy_game()` is called. They are not on the menu. Mirelle's old scenes still call the ledger and the predecessor "yours." The wanted traveller, the west beam, the grain, and the fog all let the player decide for the household: who sleeps here, whether the beam is braced, what the inn buys, and who is sent into the weather.

The innkeeper keeps the house and its rules. The protagonist is not the owner. Later gameplay direction, recorded in [decisions.md](decisions.md), adds that they stay by helping and can earn responsibility. They still do not run the ledger. The proposal for that work is [TECHNICAL_DESIGN_PROPOSAL.md](TECHNICAL_DESIGN_PROPOSAL.md).

### The economy is the old game

`InnManager`, `data/balance.json`, and the afternoon screen are the player operating a business: gold, food, supplies, wages, guest income, village reputation, and repairs. The approved direction keeps a light form of help, under the innkeeper, and keeps the four periods. It does not keep this ledger. Night in the prototype is that ledger, every day. The approved night is a rare scene. The recommendation for skipping an empty night is in [TECHNICAL_DESIGN_PROPOSAL.md](TECHNICAL_DESIGN_PROPOSAL.md).

Hardcoded routines in `InnManager` and `GameManager` belong to the retired roles. The player no longer assigns them. The characters do the work themselves, and the consequences are unchanged:

- Seren prevents a theft while she is looking after the inn.
- Mirelle's investigation sets `mirelle_notes` and can rewrite the lantern event. The night line can also say the road is "speaking in patterns."
- Vesper cuts prices while she is arranging a trade. Buying at that price keeps her on the errand until night. She can still be spoken to.

### Character data

`data/characters.json` still titles them Fallen Knight, Forbidden Scholar, and Outlaw-as-broker. Their routines are still the old guard, rumour, and trade work. The status lines are prototype presentation, not the approved story.

### Events

| Event | Conflict |
|---|---|
| The Wanted Traveller | The player controls the door. Vesper already knows a magistrate's warrant. That fixes her as an information broker. |
| The West Beam | The player spends the inn's supplies. The leak is rain, not the snowstorm. |
| Cut Grain | The player buys stock for the house. Vesper can read a cut sack and says nothing, which tells the player what kind of outlaw she is. Her past is supposed to stay uncertain longer than the others'. |
| Lights on the North Road | The closest reusable situation: lights where travellers should not be. The current variant explains them as a counted signal once Mirelle has investigated, and it attaches that discovery to the old scholar. |
| The Banner | Publicly exposes Seren as a knight in one scene. Seren is no longer the knight. A blunt public exposure also fights the rule that Mirelle's betrayer emerges gradually. |
| The Road Closes | Overlaps the trapped-inn idea. It uses fog, lets the player command everyone, can send Vesper out for coin, and says the house has learned to watch them. That last claim establishes a supernatural explanation early. |

### Dialogue

All of `data/dialogue.json` is prototype voice and prototype plot.

- Seren's three scenes are the watch, the door, and the burned village. None of that is the scholar whose research may demand innocent lives.
- Mirelle's scenes are the chalk, the nameless ledger, and the foundation invoice. None of that is the exiled knight or the rejected admirer. `mirelle_anyway` also claims "You told me not to" even when the player never forbade the cellar.
- Vesper's factor, spoons, and packed bag make her a broker who confesses on a trust threshold. The new Vesper disappears, returns exhausted, deflects, and is the hardest route to earn. A day-4 confession is too early, and raising affection by picking the warm line is the pattern the writing rules reject.
- The quiet repeat lines forget whatever just happened. Continuity is now a writing rule.
- Several choices change a second character's stats and never say why. The writing rules forbid stat changes that the dialogue does not communicate.

The epilogue in `GameManager` still narrates Calder Venn and the name in the foundation. Those sentences are prototype canon only.

### Tone and weather

The 0.1 visual direction is rain, fog, and night. The approved atmosphere is snow, cold, and the warmth inside the inn. Current narration is often ornate ("patient as a creditor," "the house has learned"). The approved style is clear modern English, with atmosphere used sparingly and mystery coming from withheld facts.

### Romance boundary

This part agrees. Adults, consent, kissing, embraces, fade-to-black, and no explicit sexual content. The prototype has not written any of the permitted intimacy. The stablehand is specified as a young adult; keep that constraint if he is implemented.

## What can be retained

Keep these as the technical spine. Retarget the fiction later. Do not throw the project out.

| System | Reuse |
|---|---|
| Godot 4.7 project, autoloads, scene shell, save slot | Unchanged as architecture. Bump the save version when story data changes so old ledgers are rejected cleanly. |
| Daily clock: morning, afternoon, evening, night | The phases can remain. What the guest does in each phase is a design decision, not a reason to delete `GameManager`. |
| `EventManager` | Once-only scenes, earliest eligible day, phase, flag conditions, and `text_if` are the right shape for a storm that changes after the player learns something. |
| `DialogueManager` | Ordered beats, trust gates, required and forbidden flags. This is how gradual revelation and "do not say what the player was never told" get enforced. |
| `GameEffects` and `Conditions` | Shared consequences for events and dialogue. Future scenes should use flags that later scenes actually read. |
| `CharacterManager` | Ids `seren`, `mirelle`, and `vesper` can stay. Stats from 0 to 100 can stay. Affection must not be the only way a romance advances. |
| Assignment blocking conversation | Useful if a character is away, searching, or resting. The current three jobs are not useful as written. |
| UI theme, choice list, dialogue panel, night report, epilogue screen | Presentation shell. The title sentence and the job buttons are copy, and that copy is obsolete. |
| Smoke scene | Keep the harness. Its assertions name the old traveller, the old quests, and Vesper's price lock. Update those assertions in the same pass that changes the content, not before. |
| JSON content pipeline | New story should arrive as data. The current JSON is the archive of the prototype, not the source to extend. |

`character-story-breakdown.md` stays. It is the inventory of what those files do, including the continuity faults the new rules exist to prevent.

## Recommended order

Follow the narrative direction's own order. Do not start a dialogue rewrite at step 1.

1. **Leave the prototype running.** It proves the clock, the choices, the save, and the report.
2. **Decide the open questions below** before writing histories into data.
3. **Write the underlying truths** for Seren, Mirelle, Vesper, the player's party, and the storm, and mark each fact approved, working, or unresolved. The writers need the truth before any scene is allowed to hide it.
4. **Decide whether the guest still makes resource choices.** If they do, specify whose stores they are and replace the three hardcoded jobs. If they do not, stop calling the afternoon a management phase and keep the clock for scenes only.
5. **Add the supporting cast as data** only after their first-version scope is chosen. The innkeeper is required by the premise, because he is the person who takes the player in.
6. **Replace JSON and UI copy in one writing pass,** scene by scene, after the arcs exist. Remove a prototype scene when its replacement is in the same change, so the game is never left with neither.
7. **Point new flags at later scenes** as part of that pass. A choice that nobody mentions later repeats the current failure.
8. **Retest** with the smoke scene once the new week can be finished, saved, and loaded.

## Decisions still required

These are not answered by the narrative direction, and they should not be invented in dialogue.

| Topic | What is already said | What is still open |
|---|---|---|
| Resource play | The innkeeper owns finances, provisions, repairs, and operations. The protagonist helps and can earn responsibility | How many tasks fit in a day, and whether the player sees his numbers. See the technical design proposal |
| A day | The prototype has four phases and seven days | Whether that length and those phases still fit a guest's week |
| Seren's cure | Her mother is gravely ill, and the ritual may require innocent deaths | The illness, the ritual, why it costs lives, how she learned of it, and whether she already understands the cost |
| Mirelle's exile | She protected enemy civilians and a rejected admirer exposed her | The order's locked name, the war, what she did, who the admirer was, how the exposure worked, and whether she expects revenge |
| Vesper's past | Withheld on purpose. She leaves and comes back exhausted | What kind of outlaw, what the absences are, who pursues her, why she returns, and what earns trust |
| The storm | Not entirely natural. One exploration is that it keeps something out | Do not treat that exploration as the explanation. The presence is undecided |
| Place names | Valthera, Edrath, the Argent Vow, the Frostvein Mountains, the Grey Marches | Working names only |
| First cast | Innkeeper, merchant, stablehand, cat, three returning adventurers | Which of them exist in the first playable story, and which mysteries they are allowed to touch |
| Romance pace | Earned, especially for Vesper. No affection from empty positive choices | Which gates are flags for witnessed trust, and which of affection, trust, loyalty, and quest remain |
| Old saves | One slot, version 1 | Reject version 1 when the story data changes |

## Explicitly not in this pass

- No new dialogue.
- No rewritten events.
- No deleted JSON.
- No answers to Seren's ritual, Mirelle's admirer, Vesper's crimes, or the thing in the storm.
