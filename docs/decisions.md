# Decisions

Living record for The Last Inn. Approved narrative premise, characters, and writing rules are in [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md). That direction supersedes the heir-and-manager premise in [game-design.md](game-design.md). The opening three days are staged in [FIRST_THREE_DAYS.md](FIRST_THREE_DAYS.md). The migration of the current build is tracked in [MIGRATION_PLAN.md](MIGRATION_PLAN.md).

## Approved narrative direction

- The player is a stranded adventurer. The innkeeper takes them in and offers lodging in exchange for help. They are not the owner, and they are not only a passing guest. They become a useful member of the household as they earn trust.
- The innkeeper remains responsible for finances, provisions, repairs, and operations. The protagonist assists and can earn greater responsibility. They never control the inn's economy directly.
- The day's help, any trip outside, and time with people compete for the same hours. The protagonist's wilderness experience can matter in events.
- The day keeps morning, afternoon, evening, and night, in that order. Morning is the start of the day and can hold quiet talk. Afternoon is the main block of activity. Evening is the return, the meal, and significant scenes. Night is occasional, for moments that need the late hour, and stays rare. These uses are not a rigid script. Household numbers, and whether an empty night is skipped, remain recommendations in [TECHNICAL_DESIGN_PROPOSAL.md](TECHNICAL_DESIGN_PROPOSAL.md). The opening's hour budgets are recorded below.
- Seren, Mirelle, and Vesper keep their names. Seren is the scholar, Mirelle is the exiled knight, and Vesper is the outlaw with an undisclosed past.
- The narrative direction uses she/her for Seren, Mirelle, Vesper, and the cat.
- The stablehand is a young adult. The innkeeper's "boy" is his manner of speaking.
- The stablehand's missing horses and the protagonist's missing companions are separate worries.
- Romance stays adult and non-explicit.
- Household trust, one person's trust, and romantic progression are separate. A missed chore does not close a romance. A breach of household trust does not automatically close every romance. Permanent route closure is reserved for a serious choice the player can understand. Mocking Seren's care on the first day costs her trust seriously and leaves the route open.
- For the opening, the working clock is hours: morning 2, afternoon 4, evening 2 for committed work, night with no routine budget. These are provisional starting values. Unused hours are valid. The first day is lighter because the protagonist is recovering. Talk does not spend hours unless a reply commits them to a task.
- In the opening, Vesper's name is not spoken at the first glimpse. The day-2 footsteps stay unidentified, including after she is seen. The locked room is a stated boundary. Forcing the door is not offered in these three days.
- Seren and the innkeeper's comfortable shorthand is a working direction. Their history is not decided.
- Prototype dialogue, events, and character summaries are not canon where they contradict that direction. They stay in the project until a later writing pass replaces them.

## Approved for the foundation

- Godot 4.7, GDScript, Windows PC, Forward+ renderer.
- Gameplay rules live in autoload managers. `scenes/main.tscn` only presents them.
- Characters, events, dialogue, and economy numbers live in `data/*.json`. New content should not require a new script.
- Events and dialogue share one effect list: gold, food, supplies, reputation, affection, trust, loyalty, quest, the same three stats applied to everyone, flags, and repair.
- Relationship stats are integers from 0 to 100.
- In the current prototype, Seren, Mirelle, and Vesper follow their own routines. The player does not assign that work. An occupied character can still be approached, and the approach does not cancel the routine. This is prototype behaviour, not the approved story. The status lines are presentation for this build, not narrative canon.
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
| Seren | She looks after the inn on her own from the afternoon. While she does, a dangerous night does not reach the strongbox. Nights where `(day * 37) % 100 < 40` are the dangerous ones: days 1, 3, and 6 |
| Mirelle | Her own investigation sets `mirelle_notes` before the evening event is chosen, so it can change that text. She also adds 2 reputation at night |
| Vesper | While she is arranging a trade, gold prices are 25% lower (integer math). Buying at that price keeps her on the errand until night |
| Window | Design viewport 1280×720. The development window opens at 1760×990, windowed and resizable, and the interface scales with it. Final display settings are not decided |
| Pronouns | The running text uses she/her. The narrative direction approves she/her for Seren, Mirelle, Vesper, and the cat |

The cast in `data/characters.json`, the six events, and the dialogue beats are the Milestone 1 prototype of the retired premise. They are not the approved story. See [MIGRATION_PLAN.md](MIGRATION_PLAN.md).

## Done in the prototype, still not the approved game

- The heir premise is obsolete. A new game plays the snowstorm opening and the first three days from [FIRST_THREE_DAYS.md](FIRST_THREE_DAYS.md). The old week is still in the project, started only by `new_legacy_game()`, and it is not on the menu.
- Characters keep independent routines. The player no longer assigns those jobs. The old consequences still happen because the characters do the work themselves.
- Occupied people can be found and spoken to. The common room says when it is empty. Those sentences are prototype copy.
- The test window is a larger windowed desktop size. It is not the commercial resolution.
- Personality scores for curiosity, defiance, vulnerability, independence, and warmth start at zero. The eyes, Seren's hands, and the innkeeper's bargain are the only choices that move them in this opening. The choice flags are saved with the scores. They are not household trust, a person's trust, or romance. A muted line on the opening screens shows the numbers for development. A fuller profile is later work.

## Still contradicting the approved premise

These stay in the build because removing them would break the playable week. They should be rewritten or retired in a later pass, not patched line by line into false canon.

- **Recommend rewrite.** Morning, afternoon, the night report, and the epilogue still speak as if the player counts the inn's money, buys its stores, and is known in the villages. Save used to say "ledger" on the menu; that menu line is gone. The night report still says "Ledger."
- **Recommend rewrite.** `data/characters.json` still titles Seren the Fallen Knight, Mirelle the Forbidden Scholar, and Vesper a broker. Their summaries and routines match those old roles. Approved identities are the reverse for Seren and Mirelle, and Vesper's past stays undisclosed.
- **Recommend rewrite.** All six events and the dialogue in `data/dialogue.json` and `data/events.json`. They use rain and fog, a player who owns the door, the cellar, and "my house," a mercenary and a king's leash, and Calder Venn. None of that is the snowstorm opening.
- **Recommend redesign, then retire the player-owned books.** Gold, food, supplies, and reputation still run the week. See the provisional table above. Under the approved direction those stores belong to the innkeeper. The pills can stay until a later task decides whether the player ever sees his numbers.

Still ahead: the first three days, hour-based activities, personal histories, and the storm. Those remain the outstanding questions below.

## Outstanding questions

1. Keep a seven-day prototype clock, or retune the length once the new arcs exist?
2. The opening uses provisional hour budgets, and unused time is allowed. Still open from the activity proposal: whether the player sees the innkeeper's numbers, how responsibility is earned, and whether a day with no night scene skips that period.
3. The first three days now include the innkeeper, Seren, the stablehand, the cat, the merchant, Mirelle, an unnamed glimpse, and the returning adventurers. Day 4 onward, and which of those people deepen after the opening, is still open.
4. The personal histories and the storm's cause are still unresolved inside the narrative direction. Do not fill them in code or dialogue until they are decided. The same holds for the violet eyes, the locked room, the footsteps, and how Seren and the innkeeper came to know each other.
5. Which art tools and licenses will be used, and what will the Steam AI disclosure say?
6. Final romance illustrations remain later work, inside the non-explicit boundary.
7. From the opening blueprint: how often the merchant returns, and when unusual goods may appear; how closely the adventurers' news may resemble the missing party; which later choice is serious enough to close a romance; and whether an apology can restore more than courtesy after the protagonist abandons the stablehand at the door.
