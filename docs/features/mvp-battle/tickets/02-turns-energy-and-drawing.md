# 02: Turns, Energy and drawing

Status: done
Blocked by: 01

**What to build:** Bring in the scene-free `Battle` model (ADR 0003) and a controller in the main scene.

When the game starts, both **Decks** are shuffled and the player's **Turn** begins:
- They draw 5 **Cards** and get 3 **Energy**.
- Counters show **Deck**, **Discard Pile** and **Energy**.
- A banner says "Your Turn".

**End Turn** discards the player's **Hand** and loses unspent **Energy**. It then runs the **Enemy**'s **Turn**, in which the **Enemy** draws and immediately ends (it takes no actions yet), and starts the player's next **Turn**. Clicking the **Deck** no longer draws.

## Acceptance criteria
- [x] `Battle` starts with seeded shuffles and the player first. It has commands for starting and ending the **Turn**, and emits signals for draws, discards, reshuffles, **Energy** changes and **Turn** changes.
- [x] Start of **Turn**: **Energy** is set to 3, then 5 **Cards** are drawn.
- [x] Drawing reshuffles the **Discard Pile** into the **Deck** when the **Deck** runs out mid-draw, and draws fewer when both are empty.
- [x] End of **Turn**: the **Hand** goes to the **Discard Pile**, **Energy** is lost, and the other side's **Turn** starts.
- [x] The scene shows the player's **Hand**, **Deck** and **Discard Pile** counts, **Energy** as "remaining/3", a **Turn** banner and an **End Turn** button. All of it is driven by `Battle` signals.
- [x] The **Deck** is no longer clickable.

## Tests
- `test_start_gives_player_five_cards_and_three_energy`
- `test_player_takes_first_turn`
- `test_end_turn_discards_hand_and_passes_turn`
- `test_next_turn_refills_energy_and_draws_five`
- `test_enemy_follows_same_draw_and_energy_rules`
- `test_draw_reshuffles_discard_pile_when_deck_runs_out_mid_draw`
- `test_draw_fewer_when_deck_and_discard_pile_are_empty`
- `test_same_seed_gives_same_shuffle`

## Playtest
1. Run the game. You see 5 **Cards**, "3/3" **Energy**, **Deck** 5, **Discard Pile** 0 and "Your Turn".
2. Press **End Turn**. The **Hand** empties, the banner shows "Enemy Turn" and then "Your Turn", and you have 5 new **Cards**. Counters: **Deck** 0, **Discard Pile** 5.
3. End the **Turn** again. A reshuffle happens and you still draw 5.
4. Clicking the **Deck** does nothing.

## Notes
- **`Battle.SideId`, not `Side`:** Godot has a built-in global `Side` enum, so an enum named `Side` breaks typed parameters with a confusing "Battle.Side vs Side" parse error.
- **Added test:** `test_end_turn_before_start_and_second_start_are_rejected`, because commands report success and change nothing on failure.
- **New Cards join the right of the Hand** (`PlayerHand` appends), so view order matches `Battle`'s Hand order.
- **Card Slots are still the old placeholder until ticket 05.** A Card dropped in a slot is still in the Battle's Hand, so it is discarded at End Turn. `Card.card_slot` records the slot so the controller can free it then; without that, slots stayed blocked after the first Turn.
