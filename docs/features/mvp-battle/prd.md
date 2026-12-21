# MVP Battle: PRD

Status: approved
Design: [design.md](./design.md)

## Problem statement

The game today is a set of mechanics with no game around them. You can click the **Deck** to draw **Cards**, drag them around and drop any **Card** into one of four slots. There are no **Turns**, no **Energy**, no **Enemy**, no **Health** and no way to win or lose. So none of the ideas (**Minions** vs **Spells**, **Block**, an **Enemy** with its own **Deck**) can be tried or tuned yet.

## Solution

One complete, replayable **Battle** against a single computer-controlled **Enemy**:
- Both sides have a **Hero** with 30 **Health**, a 10-**Card** starting **Deck** and a **Board** row of five **Card Slots**.
- **Turns** alternate, player first. Each **Turn** a side draws 5 **Cards** and gets 3 **Energy** to play **Cards**:
  - Damage **Spells** hit an enemy **Minion** or the enemy **Hero**.
  - Block **Spells** protect your own **Hero**.
  - **Minions** take a **Card Slot** and attack from the next **Turn**.
- The **Enemy** plays by the same rules using a simple, predictable strategy.
- When a **Hero** falls, a win or loss screen offers **Play Again**.

All rules live in a scene-free model (ADR 0003) and are covered by GdUnit4 tests.

## User stories

### Starting and turns

1. As a player, I want the **Battle** to start as soon as the game runs, so that I'm playing straight away.
2. As a player, I want both **Decks** shuffled at the start, so that every **Battle** plays differently.
3. As a player, I want to take the first **Turn**, so that I set the pace.
4. As a player, I want to draw 5 **Cards** automatically at the start of my **Turn**, so that I don't have to click the **Deck**.
5. As a player, I want 3 **Energy** at the start of each **Turn**, so that I have to choose what to play.
6. As a player, I want to see my **Energy** as "remaining/3", so that I know what I can still afford.
7. As a player, I want an **End Turn** button, so that I decide when I'm finished.
8. As a player, I want my unplayed **Cards** discarded and unspent **Energy** lost at the end of my **Turn**, so that each **Turn** is a fresh decision.
9. As a player, I want a "Your Turn" / "Enemy Turn" banner, so that I always know whose **Turn** it is.
10. As a player, I want to be unable to act during the **Enemy**'s **Turn**, so that the **Turns** can't get muddled.

### Deck, Hand and Discard Pile

11. As a player, I want to see how many **Cards** are in my **Deck** and **Discard Pile**, so that I can plan.
12. As a player, I want my **Discard Pile** shuffled into a new **Deck** when my **Deck** runs out, so that I never stop drawing.
13. As a player, I want a mid-draw reshuffle to keep drawing until I have 5 **Cards**, so that running out never costs me **Cards**.
14. As a player, I want to see **Cards** move from **Deck** to **Hand** and from **Hand** to **Discard Pile**, so that I can follow what happened.
15. As a player, I want **Cards** I can't play greyed out in my **Hand**, so that I don't try illegal plays. That covers unaffordable **Cards**, and **Minions** when my row is full.
16. As a player, I want to see each **Card**'s **Cost**, so that I can plan my **Energy**.
17. As a player, I want a **Hand** **Card** to enlarge when I hover over it, so that I can read it.

### Spells

18. As a player, I want to drag a Damage **Spell** onto an enemy **Minion** or the enemy **Hero**, so that I choose what it hits.
19. As a player, I want valid targets highlighted while I drag a Damage **Spell**, so that I know where it can go.
20. As a player, I want a Block **Spell** dropped anywhere on the **Board** to give my **Hero** **Block**, so that defending is quick.
21. As a player, I want **Block** from several **Spells** to stack, so that I can go all-in on defence.
22. As a player, I want **Block** to absorb damage before **Health**, so that it actually protects me.
23. As a player, I want my **Block** to reset at the start of my next **Turn**, so that it protects me through exactly one **Enemy** **Turn**.
24. As a player, I want a **Card** dropped somewhere illegal to spring back to my **Hand** with no **Energy** spent, so that mistakes are free.
25. As a player, I want played **Spells** to go to my **Discard Pile**, so that they come back after a reshuffle.

### Minions

26. As a player, I want to drag a **Minion** **Card** into an empty **Card Slot** in my row, so that I choose where it goes.
27. As a player, I want to be unable to place a **Minion** when all five of my **Card Slots** are full, so that the **Board** limit is clear.
28. As a player, I want my **Minions**' current **Attack** and **Health** shown on the **Board**, so that I can judge trades.
29. As a player, I want a **Minion** to be unable to attack on the **Turn** I place it, so that **Minions** are an investment.
30. As a player, I want to drag from one of my ready **Minions** to an enemy **Minion** or the enemy **Hero** to attack, with an arrow showing the attack, so that attacking feels direct.
31. As a player, I want each **Minion** to attack at most once per **Turn**, so that **Board** size matters.
32. As a player, I want ready **Minions** highlighted and unready ones dimmed, so that I know who can still attack.
33. As a player, I want only the attacking **Minion** to deal damage, so that attacking is never risky for it.
34. As a player, I want a **Minion** at 0 **Health** to be defeated and go to its owner's **Discard Pile**, so that the **Board** clears.
35. As a player, I want excess damage on a **Minion** to be lost, not passed on to the **Hero**, so that the rules are simple.

### Heroes and feedback

36. As a player, I want to see both **Heroes**' **Health** and **Block** at all times, so that I know who is winning.
37. As a player, I want damage numbers to pop off whatever is hit, so that I can see what happened.
38. As a player, I want defeated **Minions** to fade out, so that their removal is clear.

### The Enemy

39. As a player, I want the **Enemy** to follow exactly the same rules as me (draw, **Energy**, **Costs**, **Board** limit, **Block** reset), so that the **Battle** is fair.
40. As a player, I want the **Enemy**'s **Hand** hidden, with only its **Hand**, **Deck** and **Discard Pile** counts shown, so that there's some uncertainty.
41. As a player, I want each **Card** the **Enemy** plays to be shown briefly, so that I know what it did.
42. As a player, I want the **Enemy**'s actions spaced about 0.6 s apart, so that I can follow its **Turn**.
43. As a player, I want the **Enemy** to play the leftmost **Card** it can afford, so that its behaviour is predictable.
44. As a player, I want the **Enemy** to place **Minions** in its leftmost empty **Card Slot**, so that its **Board** is easy to read.
45. As a player, I want the **Enemy**'s **Spells** and **Attacks** to never ignore my **Minions**, so that my **Board** is contested. It defeats one if it can, otherwise hits my highest-**Attack** **Minion**, and only targets my **Hero** when I have no **Minions**.
46. As a player, I want the **Enemy**'s **Minions** to attack left to right, so that I can follow them.

### Ending and replay

47. As a player, I want the **Battle** to end the moment a **Hero** reaches 0 **Health**, even mid-**Turn**, so that the result is immediate.
48. As a player, I want a win or loss screen, so that I know the outcome.
49. As a player, I want a **Play Again** button that starts a fresh, reshuffled **Battle**, so that I can replay straight away.

### Developer

50. As a developer, I want every **Battle** rule covered by GdUnit4 tests that run headless, so that I can change rules and numbers safely.
51. As a developer, I want shuffles driven by a seedable random number generator, so that tests and bug reports are reproducible.
52. As a developer, I want **Cards** and starting **Decks** defined as `.tres` resources, so that I can tune numbers in the editor without code changes.
53. As a developer, I want the **Enemy**'s decisions in their own module, so that smarter **Enemies** can replace it later.

## Implementation decisions

Rules model (scene-free `RefCounted` classes; ADR 0003):

- **`Battle`** owns two **`BattleSide`**s, the active side, and the result.
  - Commands, each returning success and changing nothing on failure:
    - start the **Battle**
    - play the **Card** at a **Hand** index onto a target
    - attack with the **Minion** in a slot at a target
    - end the **Turn**
  - Queries: can this **Card** be played, can this **Minion** attack, valid targets for a **Card** or **Minion**, counts per zone, whose **Turn** it is, is it over and who won.
  - Signals on every state change:
    - a **Card** drawn, played or discarded
    - a reshuffle
    - damage taken (target, amount, **Block** absorbed)
    - **Block** changed
    - **Energy** changed
    - a **Minion** placed or defeated
    - a **Turn** started or ended
    - the **Battle** ended (winner)
  - Takes a `RandomNumberGenerator` (seedable) and the two starting **Deck** lists.
- **`BattleSide`** holds a **Hero**'s **Health** and **Block**, **Energy**, **Deck**, **Hand**, **Discard Pile** (ordered arrays of **Card** data) and a **Board** of exactly 5 entries, each empty or a **`MinionState`**.
- **`MinionState`** holds the **Card** data, current **Attack**, current **Health**, and whether it can attack this **Turn**. Shared **Card** resources are never mutated.
- **`BattleTarget`** is a value naming either a side's **Hero** or a side's **Card Slot** index.
- **`EnemyBrain`** is a pure decision function. Given a `Battle`, it returns the **Enemy**'s next action: play **Card** *i* at target *t*, attack from slot *s* at target *t*, or end **Turn**. It never changes state itself. The scene applies each action through `Battle` commands, one per pacing tick.

Data:

- **Card** data gains **Cost**. The Spell damage field is renamed from `attack` to `damage`, and Spells keep `block`.
- A **Spell** needs a target when its **Damage** is above 0. A **Spell** with only **Block** has no target. (No **Spell** in the MVP has both.)
- New **`DeckList`** resource: an ordered list of **Card** resources. It's used for the player's and **Enemy**'s starting **Decks**, which have the same content for now:
  - 4× Slash (Cost 1, 6 Damage)
  - 3× Guard (Cost 1, 5 Block)
  - 3× Knight (Cost 2, 3/3)
- The `Cards` enum and lookup tables in the current **Deck** script are removed.

Scenes (views):

- The main scene becomes the **Battle** scene. A **`BattleController`** creates the `Battle`, builds the views, turns drags and clicks into `Battle` commands, listens to `Battle` signals to update views, and runs the **Enemy**'s **Turn** on a roughly 0.6 s timer. On **Play Again** it builds a new `Battle`.
- The existing **Card** scene and the Spell / Minion bodies are reused. The Minion body can show live **Attack** / **Health**, and **Cards** show their **Cost**.
- The existing drag handling and mouse raycasting are kept, but legality comes from `Battle` queries; they no longer decide it themselves. The **Card Slot** stops tracking occupancy.
- The hand layout is kept for the player's **Hand**.
- The **Deck** node becomes a count display and is no longer clickable.
- New views:
  - **Hero** view (placeholder portrait, **Health**, **Block**), one per side
  - **Board** row of five **Card Slots**, one per side
  - **Discard Pile** count
  - **Energy** display
  - **End Turn** button
  - **Turn** banner
  - **Enemy** zone counts
  - "**Card** played" preview for **Enemy** plays
  - **Battle** end screen
- Layout at 1280×720:
  - **Board** **Minions** at about 55% scale in smaller **Card Slots**.
  - **Hand** **Cards** full size, enlarged on hover.
  - Top to bottom: enemy **Hero**, enemy row, player row, **Hand**.
  - Player **Hero**, **Deck** and **Discard Pile** bottom-left; **Energy** and **End Turn** bottom-right.
- A new collision layer is added for **Heroes**. Enemy **Minions** share the card layer, and the controller tells owners apart.

## Testing

All automated tests use GdUnit4, run headless (see `AGENTS.md` → Testing). They build small **Card** data in the test rather than loading the real **Cards**, unless the test is about the data, and use fixed shuffle seeds. Good tests check rules through the `Battle` / `EnemyBrain` public interface, are named after the rule, and never reach into private state.

Unit-test seams:

- **`Battle`: Turn flow.** Start gives the player 5 **Cards** and 3 **Energy** first. Ending the **Turn**:
  - discards the **Hand**;
  - passes the **Turn**;
  - resets that side's **Block** at the start of its next **Turn**;
  - draws 5 for the next side and refills its **Energy**.

  The **Enemy** is under the same rules.
- **`Battle`: drawing.** A mid-draw reshuffle of the **Discard Pile** completes the 5. With both piles empty, it draws fewer and doesn't fail.
- **`Battle`: playing Cards.**
  - **Energy** is spent by **Cost**; unaffordable plays are rejected with no state change.
  - Damage **Spells** reduce **Block** before **Health**.
  - Block **Spells** stack.
  - Played **Spells** go to the **Discard Pile**.
  - **Minions** go to the chosen empty slot. A full row or occupied slot is rejected.
  - Wrong targets are rejected: a Damage **Spell** at your own side, a **Minion** onto the enemy row.
- **`Battle`: attacks.**
  - A **Minion** can't attack on the **Turn** it's placed.
  - It can attack once per **Turn** from the next one.
  - Damage is one-way.
  - A **Minion** at 0 **Health** is defeated into its owner's **Discard Pile**.
  - Excess damage is lost.
  - Attacking with the other side's **Minion**, or from an empty slot, is rejected.
- **`Battle`: ending.** A **Hero** at 0 or below ends the **Battle** with the right winner, including from **Minion** attacks and on the **Enemy**'s **Turn**. Every command afterwards is rejected.
- **`EnemyBrain`.**
  - It plays the leftmost affordable, legal **Card**.
  - **Minions** go to the leftmost empty slot.
  - Targeting is: a **Minion** it would defeat (leftmost), else the highest-**Attack** **Minion** (leftmost if tied), else the **Hero** only when the player has no **Minions**.
  - **Minions** attack left to right.
  - It returns "end **Turn**" when nothing is left.
  - A full **Enemy** **Turn** driven by `EnemyBrain` through `Battle` ends with the expected state.
- **Data.** The starting **Deck** lists load with the agreed counts, **Costs** and values.

Scene tests (`scene_runner`, kept few):

- The **Hero** view shows **Health** and **Block** after the matching `Battle` signals.
- The Minion body shows updated **Health** after damage.

Playtest steps (the user, in the editor):

1. Run the game. You draw 5 **Cards**, have 3/3 **Energy**, and see "Your Turn".
2. Drag a Slash onto the enemy **Hero**. Its **Health** drops by 6, **Energy** shows 2/3, and the Slash goes to the **Discard Pile**.
3. Drop a Slash on empty space. It springs back and no **Energy** is spent.
4. Play a Knight into a slot. It shows dimmed, and trying to attack with it does nothing.
5. Spend all **Energy**. The remaining **Cards** grey out.
6. Press **End Turn**. The **Hand** discards, the "Enemy Turn" banner shows, and the **Enemy**'s plays and **Attacks** play out at a readable pace. Its **Attacks** go for your Knight before your **Hero**.
7. On your next **Turn**, the Knight is highlighted. Drag from it to an enemy **Minion** or the **Hero**: an arrow shows and the damage applies.
8. Play Guard, end the **Turn**, and see the **Block** absorb **Enemy** damage, then reset at your next **Turn**.
9. Play until a **Hero** falls. The win or loss screen appears, and **Play Again** starts a fresh **Battle**.
10. Check that everything fits and reads well at 1280×720.

## Out of scope

- **Runs**, **Rooms**, themes and more than one **Enemy**
- **Enemy**-specific **Cards** and art
- **Card** rewards, collecting and deck-building
- Effects other than **Damage** and **Block**
- **Hero** attacks
- **Enemy** next-move display and smarter **Enemy** behaviour
- Sound
- Saving
- Online play
- Undo
- Animations beyond those listed in the design

## Further notes

- The numbers (30 **Health**, 3 **Energy**, 5 draw, **Card** values) are placeholders to tune in playtest. Because they live in `.tres` data and constants, tuning them shouldn't require code changes to rules.
- The current drag and raycast code (`CardManager` / `InputManager`) is coupled and decides legality itself. Moving that decision into `Battle` is expected prefactoring at the start of the tickets.
