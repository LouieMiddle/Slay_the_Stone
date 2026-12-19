# MVP Battle: design

Status: approved

## Player experience

The player fights one **Enemy** in a single **Battle**. Each **Turn** they get a fresh **Hand** of five **Cards** and 3 **Energy**, and choose how to spend it: strike the **Enemy**'s **Hero** with **Spells**, raise **Block** against what's coming, or put **Minions** on the **Board** that will attack from next **Turn**. Then the **Enemy** does the same with its own **Deck**. The fun is in the trade-off each **Turn**: immediate **Damage**, protection, or **Minions** that pay off later. The **Battle** ends with a win or loss screen and **Play Again**.

## Rules

1. Each side has a **Hero** (30 **Health**, 0 **Block**), a 10-**Card** **Deck**, a **Hand**, a **Discard Pile** and a **Board** row of five **Card Slots**.
2. At the start of the **Battle**, both **Decks** are shuffled. **Turns** alternate, player first.
3. **Start of Turn**, in order: the side's **Hero**'s **Block** resets to 0; Energy is set to 3; the side draws 5 **Cards**; its **Minions** become able to attack.
4. **Drawing**: take the top **Card** of the **Deck**. If the **Deck** is empty, shuffle the **Discard Pile** into a new **Deck** first. If both are empty, stop drawing.
5. **Playing a Card** costs its **Cost** in **Energy**. A **Card** can't be played if its **Cost** is more than the remaining **Energy**.
6. **Damage Spell** (e.g. Slash): played onto a target, which is an enemy **Minion** or the enemy **Hero**. It deals its **Damage**, then goes to the **Discard Pile**.
7. **Block Spell** (e.g. Guard): played with no target. It adds its **Block** to its owner's **Hero**, then goes to the **Discard Pile**. **Block** stacks.
8. **Minion**: played into an empty **Card Slot** on its owner's row. It can't be played if all five are full. It enters with its printed **Attack** and **Health**, and can't attack this **Turn**.
9. **Attack**: once per **Turn**, a **Minion** that can attack chooses an enemy **Minion** or the enemy **Hero**. The target takes damage equal to the **Minion**'s **Attack**. The target deals nothing back.
10. **Taking damage**: a **Hero** loses **Block** first, then **Health**. A **Minion** loses **Health**. Excess damage beyond a **Minion**'s remaining **Health** is lost.
11. A **Minion** at 0 **Health** or less is defeated. It leaves its **Card Slot** and its **Card** goes to its owner's **Discard Pile**.
12. **End of Turn**: the side's remaining **Hand** goes to its **Discard Pile**, and unspent **Energy** is lost. Then the other side's **Turn** starts.
13. A **Hero** at 0 **Health** or less loses the **Battle** immediately, even mid-**Turn**. No further actions happen.
14. **Enemy** decisions, repeated until it can do nothing more, then it ends its **Turn**. These are a deliberately simple placeholder until **Enemy** behaviour gets its own design after the MVP.
    1. Play the leftmost **Card** in its **Hand** that it can afford and that has a legal play.
       - **Minions** go to the leftmost empty **Card Slot**.
       - **Damage Spells** choose a target by the targeting rule below.
    2. Then each of its **Minions** that can attack, left to right, attacks a target chosen by the targeting rule.
    3. **Targeting rule** (for both Damage **Spells** and **Attacks**):
       1. The leftmost player **Minion** this damage would defeat.
       2. Otherwise, the player **Minion** with the highest **Attack** (leftmost if tied).
       3. Otherwise, when the player has no **Minions**, the player's **Hero**.
15. **Starting Decks**, the same for both sides for now: 4× Slash (Spell, Cost 1, 6 **Damage**), 3× Guard (Spell, Cost 1, 5 **Block**), 3× Knight (Minion, Cost 2, 3 **Attack** / 3 **Health**).

## Edge cases

- **6 Damage into a Hero with 5 Block**: **Block** becomes 0 and **Health** drops by 1.
- **Slash on a 3-Health Knight**: the Knight is defeated. The extra 3 damage is lost and doesn't carry over to the **Hero**.
- **Block across Turns**: you play Guard twice (10 **Block**) and the **Enemy** hits for 3, leaving 7. The 7 is gone at the start of your next **Turn**.
- **Five Knights on your row**: a sixth Knight in your **Hand** is greyed out like an unaffordable **Card**.
- **"No valid target" for Damage Spells** can't happen in the MVP, since the enemy **Hero** is always targetable.
- **Deck runs out mid-draw**: with 2 **Cards** left in the **Deck**, you draw those 2, the **Discard Pile** is shuffled into a new **Deck**, and you draw 3 more.
- **Minion placed this Turn**: dragging it to attack does nothing (it shows as not ready).
- **Minion that already attacked**: it can't attack again until its owner's next **Turn**.
- **The player is defeated on the Enemy's Turn**: the loss screen shows straight away, and the **Enemy** stops acting.
- **Dropped in the wrong place**: a **Card** dropped somewhere illegal (a **Minion** outside an empty slot, a Damage **Spell** off any target) springs back to the **Hand**. No **Energy** is spent.
- **During the Enemy's Turn**: the player can't drag **Cards** or **Minions**, and **End Turn** is disabled.

## Feedback & feel

- **Unplayable Cards in Hand** are greyed out: unaffordable, or a **Minion** when the row is full.
- **Minion readiness**: **Minions** that can attack have a highlight; ones that can't (just placed, or already attacked) are dimmed.
- **Targeting**: while dragging a Damage **Spell** or attacking with a **Minion**, valid targets highlight. A **Minion** attack shows an arrow from the attacker to the cursor.
- **Damage and Block**:
  - Damage shows a number popping off the target.
  - **Health** and **Block** counters on the **Heroes** update with a short tick.
  - A defeated **Minion** fades out.
- **Turn transitions**:
  - "Your Turn" / "Enemy Turn" banner.
  - **Cards** animate from **Deck** to **Hand** on draw, and from **Hand** to **Discard Pile** at end of **Turn**.
- **Enemy pacing**: each **Enemy** action (play a **Card**, make an **Attack**) plays out with roughly 0.6 s between actions, so the player can follow it.
- **Counters**: **Deck** and **Discard Pile** show **Card** counts, and **Energy** shows "2/3".

## Godot shape

**Rules model (scene-free, `RefCounted`).** It owns all **Battle** state. Scenes never change state directly: they call its commands and react to its signals.

- **`Battle`** owns both sides, whose **Turn** it is, and the result. Commands return whether they succeeded:
  - `start()`
  - `play_card(hand_index, target)`
  - `attack(slot, target)`
  - `end_turn()`

  Queries (`can_play`, `can_attack`, `valid_targets`) drive greying and highlights. It emits signals for every change: `card_drawn`, `card_played`, `damage_taken`, `block_changed`, `minion_placed`, `minion_defeated`, `turn_started`, `battle_ended`. It takes a seeded `RandomNumberGenerator` for shuffles.
- **`BattleSide`** holds one side's **Hero** **Health** and **Block**, **Energy**, **Deck** / **Hand** / **Discard Pile** (arrays of `CardData`), and **Board** (5 entries, empty or a `MinionState`).
- **`MinionState`** holds runtime **Attack** and **Health** for one **Minion** on the **Board**, plus whether it can attack. The `.tres` **Card** is never mutated (see `AGENTS.md`).
- **`BattleTarget`** is either a side's **Hero** or a side's **Card Slot** index.
- **`EnemyBrain`** decides the **Enemy**'s next action from a `Battle` (`next_action(battle)`), returning a play, an attack, or "end turn". The scene runs one action per pacing tick.

**Resources (data).**

- `CardData` gains `cost: int`.
- `SpellData.attack` is renamed to `damage`. `MinionData` is unchanged.
- New **`DeckList`** Resource (`cards: Array[CardData]`), with `Cards/player_starting_deck.tres` and `Cards/enemy_starting_deck.tres`. These replace the `Cards` enum and lookup dictionaries in `deck.gd`.
- New `Cards/guard.tres`.

**Scenes (views).**

- `main.tscn` becomes the **Battle** scene. A `BattleController` script owns the `Battle`, builds the views, routes input into commands, and plays **Enemy** actions with pacing.
- Existing pieces:
  - `Card` / `Spell` / `Minion` bodies are reused.
  - The `Minion` body gains a way to show live **Attack** / **Health** from a `MinionState`.
  - `CardManager` / `InputManager` keep the drag and raycast, but ask the `Battle` whether a drop is legal instead of deciding themselves.
  - `PlayerHand` keeps layout.
  - The `Deck` node becomes a counter that no longer draws on click.
- New:
  - `HeroView` (portrait placeholder, **Health**, **Block**)
  - `BoardRow` (five `CardSlot`s, one per side)
  - `DiscardPile` counter
  - `EnergyLabel`
  - **End Turn** button
  - Turn banner
  - `BattleEndScreen` (win/loss + **Play Again**, which rebuilds a fresh `Battle`)

**Input and collision layers.** The existing layers stay: card 1, slot 2, deck 4. New: **Hero** 8. Enemy **Minions** use the card layer, and the controller tells sides apart by owner.

## Testing

- **Rules model:** `Battle`, `BattleSide`, `MinionState` and `EnemyBrain` hold every rule above. They're testable with GdUnit4 using no scene, built from small in-test `CardData` and seeded shuffles.
- **Test seams:**
  - **`Battle` turn flow**: start draws 5 and sets 3 **Energy** for the player first; `end_turn` discards the **Hand**, passes the **Turn**, resets **Block** and draws for the next side.
  - **`Battle` drawing**: reshuffles the **Discard Pile** when the **Deck** runs out mid-draw; draws fewer when both are empty.
  - **`Battle` playing Cards**: **Energy** is spent; unaffordable plays are rejected; Damage **Spells** hit **Block** before **Health**; Block **Spells** stack; **Minions** fill an empty slot; a full row is rejected; played **Cards** go to the **Discard Pile**.
  - **`Battle` attacks**: no **Attack** on the **Turn** placed; once per **Turn**; one-way damage; defeated **Minions** go to the **Discard Pile**; excess damage is lost.
  - **`Battle` ending**: a **Hero** at 0 ends the **Battle** with the right winner; commands after that are rejected.
  - **`EnemyBrain`**: plays the leftmost affordable **Card**; chooses the leftmost empty slot; applies the targeting rule (defeatable **Minion**, then highest-**Attack** **Minion**, then **Hero** only when the player has no **Minions**); attacks in order; ends its **Turn** when nothing is left.
  - **Data**: the starting **Deck** lists load with the agreed counts and values.
  - **Scene (`scene_runner`, a few)**: `HeroView` and the `Minion` body show updated numbers after the matching `Battle` signal.
- **Playtest only:** drag-and-drop to slots and targets, the attack arrow, highlights and greying, **Enemy** pacing, animations, the layout at 1280×720, and the end screen and **Play Again**.

## Decisions

1. Rules model separate from scenes: recorded as [ADR 0003](../../adr/0003-battle-rules-live-in-a-scene-free-model.md).
2. The **Enemy** uses the same Slash / Guard / Knight **Cards** for the MVP; themed **Enemy** **Cards** come with **Rooms**.
3. Layout at 1280×720:
   - **Board**: **Minions** are shown at about 55% scale in smaller **Card Slots**.
   - **Hand**: **Cards** are full size, enlarged on hover.
   - **Top to bottom**: the enemy **Hero**, the enemy row, the player row, then the **Hand**.
   - **Bottom corners**: the player **Hero**, **Deck** and **Discard Pile** bottom-left; **Energy** and **End Turn** bottom-right.

   It will be tuned in playtest.
4. The **Enemy**'s **Hand** is hidden. Only its **Hand** / **Deck** / **Discard Pile** counts show, and each **Card** it plays is briefly shown.
5. Drawing is automatic at the start of each **Turn**, and the **Deck** is no longer clickable.

6. **Enemy** targeting (rule 14) never ignores the player's **Minions**. It defeats one if it can, otherwise damages the highest-**Attack** **Minion**, and only goes for the **Hero** when the player has none. Fuller **Enemy** behaviour is designed after the MVP.

## Open questions

None.

## Out of scope

- **Runs**, **Rooms**, themes and more than one **Enemy**
- **Card** rewards, collecting and deck-building
- **Effects** other than **Damage** and **Block**
- **Hero** attacks
- **Enemy** next-move display and smarter **Enemy** behaviour
- Sound
- Saving
- Online play
- Undo
