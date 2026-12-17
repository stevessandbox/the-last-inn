# Character and story arc breakdown

> Audit of the Milestone 1 prototype. It is not approved canon. The player no longer assigns jobs: those routines now run on their own, and an occupied character can still be approached. Passages below that say "assigned" or "unassigned" describe the build before that change. The events, stats, and dialogue beats are otherwise the same. [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md) replaces the heir premise and redefines Seren, Mirelle, and Vesper. The four-period day and the helper role are approved there and in [decisions.md](decisions.md). This file remains the map of what the current JSON and epilogue actually do. The migration is in [MIGRATION_PLAN.md](MIGRATION_PLAN.md). The clock recommendation is in [TECHNICAL_DESIGN_PROPOSAL.md](TECHNICAL_DESIGN_PROPOSAL.md).

Reading guide for the prototype week. This document does not add plot. It sorts what is already written into four layers:

| Layer | Source | Meaning |
|---|---|---|
| Canon | `docs/game-design.md` | Creative intent. Character concepts are explicitly provisional. |
| Prototype | `data/*.json`, night report, epilogue | What the current build can show. |
| Provisional | `docs/decisions.md` | Implementation choices that are not locked. |
| Not established | Absent from all of the above | Left blank on purpose. |

In this audit, "Canon" means the 0.1 design document. Approved canon is now [NARRATIVE_DIRECTION.md](NARRATIVE_DIRECTION.md). The heir described below is the prototype's player, not the current premise.

Adulthood is a project rule: every romanceable character must be an adult, and intimacy must be consensual. No scene gives an age. The prototype's romance is conversation only. Kissing, embraces, shared beds, and fade-to-black are permitted by the design document and are not written yet.

Pronouns: the narrative direction uses she/her for Seren, Mirelle, and Vesper. This audit's later pages still describe the prototype, in which that wording for Mirelle and Vesper had not yet been confirmed.

The prototype player is the heir of the inn. Their name, past, and personality are not established. A previous keeper exists in Mirelle's scenes and is also unnamed.

---

## Where the week actually stands

The design document asks for three personal stories: Seren reconciling with a refused massacre and finding a purpose; Mirelle facing the cost of forbidden knowledge; Vesper learning loyalty and a reason to stay. The prototype touches each theme once, then stops.

The epilogue says so in the game: "This week is a beginning, not a finished fate. The larger routes are still unwritten."

What a playthrough can currently do:

- Hear six scheduled situations and, if a character is free that evening, up to three personal conversations each.
- Move affection, trust, loyalty, and a quest counter.
- Change one later text: Mirelle's notes rewrite the lantern scene.
- Change two epilogue sentences: Calder Venn's fate, and whether the foundation name is followed, heard, or buried.

What it does not do: remember most choices in later speech, show these three people reacting to each other, or end anyone's story.

```mermaid
flowchart LR
  player[Player]
  seren[Seren]
  mirelle[Mirelle]
  vesper[Vesper]

  player -->|watch offered, then confession if trust holds| seren
  player -->|ledger and cellar| mirelle
  player -->|a deal, then stay or leave| vesper
  seren -.->|no scene between them| mirelle
  mirelle -.->|no scene between them| vesper
  vesper -.->|no scene between them| seren
```

Dotted lines are absence, not a hidden rivalry or friendship. A few choices change a second character's numbers without a line of dialogue. Those are listed under each event. They are not relationships.

---

## Seren

**Canon.** The Fallen Knight. Protection. A former knight stripped of her title after refusing an order to massacre civilians. Reserved, disciplined, honourable, emotionally guarded. Personal story: reconcile with that past and find a purpose again.

**Prototype, beyond the canon.** She carries a sword she has not drawn since she arrived. She offers to stay awake in case something comes out of the trees. She will not sit with her back to the door, and she says sitting is how people are found. If her trust is at least 10 from day 4 on, she tells the player she was ordered to burn a village that had already surrendered, refused, and lost the cloak, the name, and the pension. On day 5 a mercenary calls her service "the king's leash." The design document does not name a king, a village, a cloak, or a pension. Those details exist only in the prototype.

**Not established.** Why she came to this inn. Who gave the burn order. Whether anyone is hunting her. What purpose she wants now. What she thinks of Mirelle or Vesper. Any romantic feeling. The line about being found is not explained.

### Portrait

| Question | What is written |
|---|---|
| History | Canon: refused a civilian massacre and lost her title. Prototype adds a surrendered village, fire, a confiscated cloak, name, and pension, and a mercenary who ties her to a king. |
| Traits on the page | She speaks in short arrangements. She faces the door. She tells the worst fact to the fire rather than to the player's face. |
| Why she is here | Not stated. The world's premise is that the inn shelters people with nowhere else. She herself only offers a watch. |
| Immediate goal | The watch. "I will be awake. That is the arrangement I am offering." |
| Secret | The refused burn order, and only if `seren_past` plays. The banner can reveal her reputation to the room even if she never confesses. |
| Fear and conflict | Shown, not named: she behaves as if being still or seated makes her easy to find. Canon frames the conflict as past against purpose. The prototype never shows the new purpose. |
| First stance toward the player | Not spoken. Starting numbers are the only evidence: affection 2, trust 8, loyalty 6, the highest trust and loyalty of the three. She opens with a duty, not a confidence. |
| What would change her | The written choices. Respect for the watch raises trust or loyalty. Offering to share it raises affection. Calling the refusal desertion cuts trust, loyalty, and affection. Standing beside her at the banner raises all three and the quest counter. Sending her out of the room cuts them. None of these choices change her later lines. |
| The other two | Not established. If the player laughs off the banner, Vesper's affection rises by 2 with no explanation. |

### Arc

```mermaid
flowchart LR
  arrival[Arrival]
  post[The watch]
  door[The door at her back]
  confession[The surrendered village]
  banner[The banner]
  resolution[Resolution]

  arrival --> post --> door --> confession --> banner --> resolution
```

| Stage | Status | What happens | What she wants | What the player learns | What changes the relationship |
|---|---|---|---|---|---|
| Arrival | Prototype, thin | She is already at the inn with an undrawn sword. | Not stated. | She is keeping a watch, not relaxing into shelter. | None yet. |
| Initial relationship | Implemented, `seren_watch`, day 1+ | She offers to stay awake after the guests sleep. | To be on watch. | The arrangement is her idea. | "Safer with you" builds trust and loyalty. "You do not have to carry it alone" builds affection. "Keep your distance" reduces trust and affection. |
| Developing trust | Implemented, `seren_corner`, day 2+ | She has stood since noon and refuses a seat with her back to the door. | To be the one who does the finding. | She treats rest as exposure. The threat is not named. | A corner seat builds trust and affection. Making her eat builds affection and loyalty. Letting her stand builds trust and loyalty. |
| Personal revelation | Conditional, `seren_past`, day 4+, trust at least 10 | She tells the fire about the village, the refusal, and the stripped cloak, name, and pension. | Not stated in the scene. The design document calls this reconciliation. | The massacre has a specific shape. She thinks the order was worthless and that she cannot wear the old rank. | Defending her duty builds affection, trust, and quest. Sitting in silence builds affection, trust, and loyalty. Calling it desertion cuts all three. If trust never reaches 10, this scene never happens. |
| Major turning point | Implemented as an event, not as a conclusion, `the_banner`, day 5 | A mercenary shames her in the common room. The player stands with her, sends her out, or laughs. | Not stated. The room is waiting to see if the inn agrees with the mercenary. | Other people recognise her service. The word "king" appears here for the first time. | Standing with her is the largest positive swing she has, and the only public one. Dismissal is the largest punishment. Laughter costs her trust and, without a spoken cause, pleases Vesper. |
| Resolution | Not implemented | The epilogue prints her four numbers and one of four stock sentences. | — | The game says the route is unwritten. | No scene shows a new purpose, a reconciled past, or a choice to stay. |

`seren_quiet` repeats after her unique scenes: "The conversation ends where her duty begins." It does not reflect the confession or the banner.

Quest points are not a quest. She can gain one from defending her refusal, and one from the player standing with her. Nothing describes a quest step.

---

## Mirelle

**Canon.** The Forbidden Scholar. Knowledge. A wandering scholar of forbidden magic, expelled from several institutions. Intelligent, curious, calculating, secretive. Personal story: the cost of forbidden knowledge and the consequences of pursuing answers.

**Prototype, beyond the canon.** She is already in the old ledger. She brought chalk she did not buy from the player. She says the predecessor bought salt, nails, and too much chalk, and that chalk is for circles or for hiding circles. She says the predecessor stopped writing names and left only sums. If allowed into the cellar, she returns with a rubbing: a name cut into the foundation like an invoice, signed by a mason, evidence that someone was paid to forget the inn. If not allowed, she looks anyway and calls that her only kind of apology. The summary line says she treats the inn as a text that has already been altered.

**Not established.** Why she chose this inn. Which institutions expelled her, or for what. Any forbidden spell, book, or personal price she has already paid. The predecessor's name. The name in the stone. Whether the erased ledger names and the foundation invoice are the same mystery. What she thinks of Seren or Vesper.

### Portrait

| Question | What is written |
|---|---|
| History | Canon: expelled more than once for forbidden study. Prototype: that history is never spoken. Her scenes are about the inn's records, not her expulsions. |
| Traits on the page | She walks in already investigating. She handles the ledger as if it could cut. She distinguishes an apology from obedience. |
| Why she is here | Not stated. Her immediate work is the book and the cellar. |
| Immediate goal | To learn whether the chalk was for circles or for a cover-up, then to follow or bury the mason's name. |
| Secret | She will search after being told not to. The inn's secret, as far as the text goes, is that someone paid for it to be forgotten. Her own past is not revealed. |
| Fear and conflict | Canon: knowledge has a cost. Prototype: the cost is a choice between following a name and plastering it over, plus the breach of searching anyway. She does not say what she fears. |
| First stance toward the player | Not spoken. Starting numbers: affection 3, trust 6, loyalty 2. She uses the player's ledger without asking and requests the cellar. |
| What would change her | Permission builds trust, affection, and quest, and opens the rubbing scene. Refusal lowers trust and raises loyalty by 1, which no line explains. Asking her to predict the find builds trust and affection but does not answer the question. Later, "follow the name" or "bury it" moves trust in opposite directions. Telling her to pack cuts trust, loyalty, and affection. She still does not leave. |
| The other two | Not established. Sheltering Calder Venn raises her trust by 3 with no line. |

### Arc

```mermaid
flowchart LR
  arrival[Arrival]
  chalk[The chalk]
  sums[Names and sums]
  branch{Cellar permitted?}
  invoice[The invoice]
  anyway[She looked anyway]
  resolution[Resolution]

  arrival --> chalk --> sums --> branch
  branch -->|allow_cellar| invoice --> resolution
  branch -->|any other result| anyway --> resolution
```

| Stage | Status | What happens | What she wants | What the player learns | What changes the relationship |
|---|---|---|---|---|---|
| Arrival | Prototype, thin | She is already reading. | Not stated. | She came with her own chalk and an interest in the books. | None yet. |
| Initial relationship | Implemented, `mirelle_chalk`, day 1+ | She points at salt, nails, and chalk in the ledger and asks for the cellar. | To know which use the chalk had. | The previous keeper bought supplies a kitchen does not need. Chalk may mean ritual circles. | "Study it, and tell me" sets `allow_cellar`. "Leave it alone" does not. "Tell me what you expect first" also does not set the flag, and the scene ends before she answers. |
| Developing trust | Implemented, `mirelle_predecessor`, day 2+ | She says the last month of the ledger is sums without names. | The player to treat that silence as deliberate. | People at the inn were reduced to figures. She does not think the keeper was illiterate. | Restoring names builds trust, affection, and loyalty. Calling names a luxury cuts trust and loyalty. "Whose names?" builds trust and quest. She never answers. |
| Personal revelation | Split, day 4+ | Permitted: she shows a signed invoice cut into the foundation. Not permitted, or never told yes: she confesses she looked anyway. | To follow the name, or to be allowed to keep looking. | Someone was paid to make the inn forgettable. A mason signed the work. The text of the name is not shown. | Follow: trust, affection, quest, `followed_the_name`. Bury: loyalty and affection up, trust down, `buried_the_name`. Hearing her out after the trespass sets `heard_the_name`. Ordering her to pack sets `rebuked_mirelle` and no departure. |
| Major turning point | Partially the revelation itself | The follow / bury / rebuke choice is the strongest decision she receives. The lanterns can become her discovery if she was assigned to investigate, which is a different track from the cellar. | To see whether the player treats a signal as a signal. | Three blinks and darkness, if `mirelle_notes` is set. Otherwise the guests merely disagree about the number of lights. | Recording the pattern builds her trust, affection, and quest even if she never took part. |
| Resolution | Not implemented | One epilogue sentence if the name was followed, heard, or buried. Rebuke has no sentence. | — | "She will not be finished with it when the week is." | Expulsion, forbidden practice, and the cost of knowing are still not dramatized. The erased guest names are never identified. |

`mirelle_quiet` is a request to be left alone. It does not mention the foundation.

Assigning her to investigate is not this arc. It sets `mirelle_notes` for the lantern text and adds a night line: "The road is speaking in patterns, not weather." That line can appear on night 1, before the lanterns exist as a scene.

---

## Vesper

**Canon.** The Outlaw. Commerce. A smuggler and information broker who profits from difficult circumstances. Charming, opportunistic, unpredictable, self-interested. Personal story: loyalty, trust, and a reason to stay.

**Prototype, beyond the canon.** She knows the village factor cheats the inn, and offers grain under his price at the cost of a bad reputation. She counts the spoons, reports two missing, and says she did not take them. She calls the habit both a kindness and a method. She recognises Calder Venn and separates his guilt from the magistrate's price. From day 4, if her trust is at least 6, her pack is by the door and she says she was going to leave before the roads closed, that places which need her tend to sink, and that still being here is as close as she comes to a confession. The summary calls charm a tool and loyalty something she does not sell cheaply.

**Not established.** Why she stopped at this inn. The factor's name, and whether he ever appears. Where the two spoons went. How she knows Calder Venn. Any earlier place that sank. What she is withholding in the first conversation. What she thinks of Seren or Mirelle.

### Portrait

| Question | What is written |
|---|---|
| History | Canon: smuggler and broker. Prototype: no past job, route, or lost place is described. She states a pattern, not a biography. |
| Traits on the page | She leads with a deal. She cases a room and says so. She withholds comment on the cut grain. She treats payment for staying as an insult in the numbers, if not in a follow-up speech. |
| Why she is here | Not stated. She is available for trade and information, and she is considering leaving. |
| Immediate goal | A grain arrangement around the factor, then a decision about her pack. |
| Secret | Not revealed. The player can ask what she is not saying. The conversation ends there. |
| Fear and conflict | Her own line: places that need her sink, and she is usually gone by then. Canon adds the conflict between self-interest and staying. The prototype gives the choice and no aftermath. |
| First stance toward the player | Not spoken. Starting numbers: affection 6, trust 4, loyalty 2. She is the warmest on arrival and the least bound. The first scene is a proposition. |
| What would change her | Accepting her terms raises affection and loyalty more than trust, and sets `vesper_terms`, which nothing later reads. Honest trade raises trust sharply. Asking about the unspoken part cuts trust and raises affection. Thanking her for the spoons builds all three. Paying her to inventory the house builds loyalty. Asking her to stay through the week, "not as a bargain," is the only choice that raises her quest counter. Paying her 8 gold to stay raises loyalty by 1 and cuts affection and trust. |
| The other two | Not established. She is the one who names Calder Venn. Seren and Mirelle do not answer her. |

### Arc

```mermaid
flowchart LR
  arrival[Arrival]
  factor[The factor]
  spoons[The spoons]
  pack[The pack by the door]
  fog[The road closes]
  resolution[Resolution]

  arrival --> factor --> spoons --> pack --> fog --> resolution
```

The pack scene is easy to miss. It needs trust of at least 6. She starts at 4. Selling Calder Venn drops her trust by 8. Turning him away drops it by 6. Those choices can close the only scene in which she talks about staying.

| Stage | Status | What happens | What she wants | What the player learns | What changes the relationship |
|---|---|---|---|---|---|
| Arrival | Prototype, thin | She is in the inn, playing with a coin, watching the door. | An opportunity. | Nothing about her past. | None yet. |
| Initial relationship | Implemented, `vesper_factor`, day 1+ | She offers undercut grain and warns that the factor will call the inn difficult. | The deal, on her description of herself: she cheats people who can afford it, usually. | The inn is already being cheated. A legal alternative will cost reputation. | Her terms: affection, loyalty, a little trust. Honest trade: a large trust gain. Pressing her: trust down, affection up, no disclosure. |
| Developing trust | Implemented, `vesper_spoons`, day 2+ | She has counted the spoons against the drawer. | To know the room before someone else does. | Two spoons are gone. She wants that read as method and as kindness. | Thanks build trust, loyalty, and affection. Telling her to stop cuts trust and affection. Paying the habit costs 3 gold and builds loyalty. The missing spoons are never found. |
| Personal revelation | Conditional, `vesper_stay`, day 4+, trust at least 6 | The pack is packed and not yet shouldered. She calls remaining a confession. | She does not ask outright. The player infers stay, release, or payment. | She leaves places that begin to need her. She has not left this one. | "Stay as yourself" is her best swing and her only quest point. Releasing her builds trust and affection and lowers loyalty. Buying her stay wounds affection and trust. |
| Major turning point | Two events, neither tied to the confession | Day 1, she identifies Calder Venn. Day 6, the player can send her into the fog for 4 gold. | On day 1 she withholds judgment of Venn. On day 6 her want is not asked. | She is informed enough to recognise a wanted man, and the magistrate is not paying for nuance. | Shelter builds her trust and loyalty. Turning Venn away or selling him cuts trust; selling also cuts loyalty and affection. The fog order cuts loyalty and trust. Neither event checks `asked_vesper_to_stay`, `released_vesper`, or `bought_vespers_stay`. |
| Resolution | Not implemented | She is still in the inn the next evening, including after being released or sent into the fog. | — | No reason for staying is shown landing. | `vesper_quiet` smiles and lets the moment pass, whatever happened to the pack. |

Her commerce role in play is a 25 percent price cut while she is arranging a trade. Using that price keeps her on the errand until night. She can still be spoken to. The factor scene and the price cut do not mention each other. The day 3 cut-grain offer is a second, separate deal.

---

## The seven-day prototype

Events are not pinned to a calendar date. Each has a first legal day and plays once, on the next afternoon or evening that is still empty. Because an unresolved event blocks the clock, a continuous game meets them in this order. Personal conversations are not on this clock. They play from earliest to latest, including while that person is occupied, and several can happen on the same evening.

```mermaid
flowchart TD
  d1a["Day 1 afternoon: assignments and purchases only"]
  d1e["Day 1 evening: The Wanted Traveller"]
  d2a["Day 2 afternoon: The West Beam"]
  d2e["Day 2 evening: no scheduled event"]
  d3a["Day 3 afternoon: Cut Grain"]
  d3e["Day 3 evening: no scheduled event"]
  d4a["Day 4 afternoon: no scheduled event"]
  d4e["Day 4 evening: Lights on the North Road"]
  d5e["Day 5 evening: The Banner"]
  d6e["Day 6 evening: The Road Closes"]
  d7["Day 7: no scheduled event, then the epilogue"]

  d1a --> d1e --> d2a --> d2e --> d3a --> d3e --> d4a --> d4e --> d5e --> d6e --> d7
```

| Day | Shared situation | Who it involves | Character-specific material available the same day | Choice that reaches forward |
|---|---|---|---|---|
| 1 | The Wanted Traveller, evening | Vesper speaks. Seren's and Mirelle's numbers can move. Calder Venn never returns. | First talk with anyone left unassigned. | The three flags are epilogue-only. They do not change later scenes. |
| 2 | The West Beam, afternoon | The building. Seren loses trust if it is left. | Second talk, if the first is already done and they are free. | `roof_repaired` and `roof_ignored` are never read again. The nightly decay line is separate. |
| 3 | Cut Grain, afternoon | Vesper understands the knot and does not explain it. Seren's trust moves with the price. | Third talks are not open yet. Seren's and Vesper's revelations wait for day 4. Mirelle's rubbing also waits for day 4. | `bought_cut_grain` is never read again. No link to the factor. |
| 4 | Lights on the North Road, evening | Guests. Mirelle, if she has been assigned at least once. Otherwise the room only has a disagreement. | Seren's confession, if trust is at least 10. Mirelle's rubbing or trespass. Vesper's pack, if trust is at least 6. | `mirelle_notes` changes the event's text. `lights_recorded` and `lights_brokered` are never read again. |
| 5 | The Banner, evening | Seren, a mercenary, the room. Vesper's affection can rise if the player laughs. | Any revelation still unheard. | `stood_with_seren`, `sent_seren_out`, and `laughed_off_banner` are never read again. The confession does not mention this scene, and this scene does not mention the confession. |
| 6 | The Road Closes, evening | All three, as "everyone." Vesper alone can be sent out. | Repeat visits only, unless a gated scene was missed. | Stay, choice, and sending her out are epilogue-silent. They ignore her pack scene. |
| 7 | None | — | Last chance to speak. | Night report, then the epilogue. |

Day 7 has no situation. The design document's "generate the following day's events" does not add a new story beat after day 6.

### Where the arcs intersect

They share a room more often than they share a plot.

| Intersection | What the text does with it |
|---|---|
| Vesper names Venn while Seren is the inn's guard | Seren's trust rises if he is refused and falls if he is hidden or sold. She never says why. |
| Mirelle and the same shelter | Her trust rises by 3. She never says why. |
| Mirelle's notes and the lanterns | The only implemented story dependency between a character's work and a shared event. |
| Seren's confession and the banner | Same subject, no shared sentences. Either can happen without the other. The banner does not require her trust. |
| Vesper's decision to remain and the fog | The fog can ignore a promise to stay, a release, or a paid stay. |
| All three on day 6 | One choice raises everyone's loyalty and affection, or everyone's trust. It does not branch by person. |
| Any pair among the three | No conversation, opinion, or shared history is written. |

### Dependencies that exist

```mermaid
flowchart TD
  assign["Assign Mirelle on any afternoon"]
  notes["mirelle_notes"]
  lights["Lights text: three blinks, then dark"]
  plain["Lights text: the guests disagree"]

  assign --> notes --> lights
  plain

  chalk["mirelle_chalk completed"]
  permit["Study it, and tell me"]
  other["Refuse, or ask her to explain first, or never resolve the scene"]
  invoice["mirelle_invoice"]
  anyway["mirelle_anyway: You told me not to"]

  chalk --> permit --> invoice
  chalk --> other --> anyway
  other --> anyway
```

`mirelle_anyway` does not check that the cellar was discussed. If the player never finishes `mirelle_chalk`, the day 4 scene still says "You told me not to." That sentence is accurate only after the refusal.

No other event reads a story flag. Calendar order is the only reason the beam precedes the grain, or the banner precedes the fog.

### Epilogue, as implemented

Not an ending. A ledger.

| Condition | Sentence |
|---|---|
| Reputation 61 or higher | Travellers speak of the inn as a promise. |
| Reputation 15 or lower | The villages are forgetting the road. |
| Otherwise | A rumour with a warm hearth. |
| `sold_wanted` | The coin remains; the taste does not. |
| else `sheltered_wanted` | A hunted man slept under the roof. |
| else `turned_away_wanted` | Venn was turned into the rain; the magistrate may have heard a favourable version. |
| `followed_the_name` or `heard_the_name` | Mirelle will not be finished with the name. |
| else `buried_the_name` | The name stays buried, and she knows where. |
| Each character | The four stats, then a formula. |

The formula, not a scene: loyalty and trust both at least 12 gives "has a reason to remain." Trust at 4 or below gives "trust is thin." Affection at least 12, if trust is higher than 4, gives "warmth, carefully held." Anything else is "unfinished." A ruined week still reaches this screen.

---

## Dialogue audit

Nothing below is a rewrite. It is context the current lines assume or fail to supply. Stat changes without a later line are listed only where they contradict the spoken scene or invent a reaction the player cannot hear.

### The player is told they already did something

| Scene | Assumption | Missing context |
|---|---|---|
| `mirelle_anyway` | "You told me not to." | True only for "Leave the cellar alone." Also plays if the player asked her to explain first, and if the player never had the chalk conversation at all. |
| `mirelle_anyway` | She looked, and the foundation is signed like a bill of sale. | The player may not have heard of the cellar, the chalk, or a foundation. |
| `the_road_closes` | "The house looks at you, because the house has learned to do that." | No earlier scene establishes that the building notices people. Mirelle's invoice says a person was paid to forget the place. That is a different claim. The fog event does not require her scenes. |

### References with no establishment

| Scene | Reference | What the player has not been given |
|---|---|---|
| `vesper_factor` | "Your factor." | No factor has been named, met, or shown cheating. |
| `vesper_stay` | "Before the roads closed." | Can play on day 4. The road becomes impassable on day 6. She may mean a general fact. Nothing says so. |
| `the_banner` | "The king's leash." | The design document and `seren_past` say a title, a cloak, a name, and a pension. They do not say a king. The banner does not require the confession, so this can be the player's first news of her past, delivered as an insult rather than an explanation. |
| `wanted_traveller` | Calder Venn, a burned tollhouse, the magistrate, a rider who can be sold the name. | Introduced in the scene itself, which is fair. Nothing later tells the player whether Venn was guilty, who the rider was, or what the magistrate did. |
| `mirelle_chalk` | Circles, and hiding the marks circles leave. | Forbidden magic is her canon history. The prototype never shows a circle, a working, or a consequence. |
| Night report, any night she works | "The road is speaking in patterns, not weather." | Can print three days before the lantern scene, and on nights with no rumour to investigate. |

### Motivations that stay unclear

| Person | Unclear point |
|---|---|
| Seren | She offers the watch and fears being found. She never says whether the inn is a post, a hiding place, or a penance. |
| Mirelle | She wants the cellar immediately. She never connects that want to her expulsions or to a question of her own. Asking "what do you expect to find?" receives no answer. Asking "whose names were removed?" receives no answer. |
| Vesper | She offers a crime-adjacent discount, counts the silver, and then is almost ready to leave. The player can ask what she is hiding. She is given no reply. Why this inn, rather than the next road, is not said. |
| All three | Assignment text gives them jobs. No scene shows them accepting those jobs, being paid, or choosing the inn over the road. |

### Turns that happen faster than the writing supports

| Turn | Why it is abrupt |
|---|---|
| Several beats in one evening | The next conversation is offered as soon as the previous choice is made. Seren can go from "I will be awake" to the village burning in a single night if the earlier beats were missed and her trust is already high. |
| `mirelle_predecessor` to the rubbing | The ledger mystery is names reduced to sums. The next revelation is a mason's signature in stone. Nobody connects them. |
| `seren_past` to `seren_quiet` | After the massacre, the next available line is a nod and a return to duty. The banner, if it has not happened, also ignores the confession. |
| `vesper_stay` to the fog, or to `vesper_quiet` | Stay, release, and payment have no answering speech. Sending her out for 4 gold can follow "stay as yourself" with no acknowledgment. |
| `rebuked_mirelle` | "Then you can pack" leaves her in the household, available for the quiet line. |
| `released_vesper` and `sent_vesper_out` | She is still present the next evening. |
| Refusal in the chalk scene | Trust falls by 2 and loyalty rises by 1. The lines do not say she respects the boundary. |
| Shelter | Mirelle's trust rises. No motive is available to the player. |
| Laughing at the banner | Vesper's affection rises. She has no line about Seren, the mercenary, or the joke. |

### Scenes that do not join the stated arc

| Material | Disconnect |
|---|---|
| Seren's design arc | Reconciliation and a new purpose. The prototype has the refusal and a public shaming. It does not have the purpose. |
| Mirelle's design arc | The cost of forbidden knowledge. The prototype investigates the building. Her expulsions, her methods, and a price she pays for an answer are absent. Looking anyway is the nearest approach, and it is not followed by a consequence. |
| Vesper's design arc | A reason to stay. She can choose, in one speech, and the story never shows the reason or the staying. |
| Cut grain beside the factor | Two grain deals, one spoken and one staged, with no memory of the other. Honest trade with Vesper does not change the driver's offer. |
| West beam | A house problem. Seren's trust moves. It does not meet her history or her watch. |
| Romance | No beat is romantic. Affection rises for protection, honesty, food, and not treating a person as a purchase. That can support a later intimacy. It is not intimacy yet, and nothing says the characters want it. |

### Conversations missing if the current text is to make sense

These are gaps, not proposed scenes.

1. A reason each of them is at the inn, before they are given jobs.
2. Mirelle's answer to "what do you expect?" and to "whose names?"
3. A cellar scene that distinguishes "you asked me to wait" from "you forbade me" from "we have not discussed this."
4. What the foundation name is, or an honest admission that she will not read it yet.
5. Whether the missing ledger names and the mason's mark belong to one secret.
6. Vesper's answer to "what are you not saying?"
7. What the factor did, and whether the cut sacks are her deal or someone else's.
8. What happened to the two spoons.
9. A spoken reaction from Seren to Venn, and from Seren to the banner after she has already told the truth.
10. What "the king's leash" means, in her words, if the mercenary is going to say it.
11. A result for "pack," "leave if you must," and "go into the fog," including the possibility that they remain, stated on purpose.
12. Any line in which one of the three acknowledges another.
13. A last conversation that knows what the week did. The quiet lines currently erase it.

### Flags written and never read

`roof_repaired`, `roof_ignored`, `bought_cut_grain`, `lights_recorded`, `lights_brokered`, `stood_with_seren`, `sent_seren_out`, `laughed_off_banner`, `asked_them_to_stay`, `left_the_choice`, `sent_vesper_out`, `vesper_terms`, `asked_vesper_to_stay`, `released_vesper`, `bought_vespers_stay`, `rebuked_mirelle`.

The wanted-traveller flags and the foundation flags are the only story flags the epilogue reads. `mirelle_notes` and `allow_cellar` are the only flags that change a later scene.

---

## What not to treat as decided

- Mirelle's and Vesper's pronouns.
- Seven days versus a longer week.
- Whether a failing inn should end early.
- Any romantic progression beyond the affection numbers.
- The three personal stories in the design document. They are the intended subjects. They are not yet plots.
- Everything this audit says is missing. Filling it is a later writing task.
