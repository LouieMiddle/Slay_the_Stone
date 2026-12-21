# 04: Win, loss and Play Again

Status: done
Blocked by: 03

**What to build:**
- When a **Hero** reaches 0 **Health** or less, the **Battle** ends immediately, even mid-**Turn**.
- A win or loss screen appears.
- **Play Again** builds a fresh, newly shuffled **Battle**.
- After the end, no command does anything.

## Acceptance criteria
- [x] `Battle` ends and reports the winner the moment a **Hero** is at 0 or less, and emits a **Battle**-ended signal.
- [x] Every command after the end is rejected with no state change.
- [x] The end screen shows win or loss and blocks input to the **Battle** behind it.
- [x] **Play Again** starts a new **Battle**: full **Health**, fresh shuffle, the player's first **Turn**.

## Tests
- `test_battle_ends_when_enemy_hero_reaches_zero`
- `test_battle_ends_when_player_hero_reaches_zero`
- `test_overkill_still_ends_battle`: a **Hero** going below 0 still ends the **Battle**.
- `test_commands_after_end_are_rejected`

## Playtest
1. Slash the **Enemy** **Hero** down to 0. You may need to temporarily lower its starting **Health** in the data to make this quick. The win screen appears mid-**Turn**.
2. Press **Play Again**. Both **Heroes** are back to 30, you have a fresh **Hand**, and it's your **Turn**.

## Notes
- **Play Again reloads `main.tscn`** rather than resetting each view, so the new Battle and all its views start clean.
- **The end screen lives on a `CanvasLayer`** so it draws above the Cards. Input is blocked by turning off `InputManager`'s input processing (its raycast drag runs in `_input`, before any GUI could stop it).
- **A winning Spell still finishes resolving:** it goes to the Discard Pile and `card_played` fires after `battle_ended`. Nothing else happens afterwards.
- **`HERO_HEALTH` is a constant in `battle.gd`**, so the quick-win playtest needs a temporary code edit.
