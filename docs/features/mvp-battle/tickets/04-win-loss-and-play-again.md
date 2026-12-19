# 04: Win, loss and Play Again

Status: ready
Blocked by: 03

**What to build:**
- When a **Hero** reaches 0 **Health** or less, the **Battle** ends immediately, even mid-**Turn**.
- A win or loss screen appears.
- **Play Again** builds a fresh, newly shuffled **Battle**.
- After the end, no command does anything.

## Acceptance criteria
- [ ] `Battle` ends and reports the winner the moment a **Hero** is at 0 or less, and emits a **Battle**-ended signal.
- [ ] Every command after the end is rejected with no state change.
- [ ] The end screen shows win or loss and blocks input to the **Battle** behind it.
- [ ] **Play Again** starts a new **Battle**: full **Health**, fresh shuffle, the player's first **Turn**.

## Tests
- `test_battle_ends_when_enemy_hero_reaches_zero`
- `test_battle_ends_when_player_hero_reaches_zero`
- `test_overkill_still_ends_battle`: a **Hero** going below 0 still ends the **Battle**.
- `test_commands_after_end_are_rejected`

## Playtest
1. Slash the **Enemy** **Hero** down to 0. You may need to temporarily lower its starting **Health** in the data to make this quick. The win screen appears mid-**Turn**.
2. Press **Play Again**. Both **Heroes** are back to 30, you have a fresh **Hand**, and it's your **Turn**.

## Notes
