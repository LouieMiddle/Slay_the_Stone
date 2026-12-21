# 05: Placing Minions on the Board

Status: done
Blocked by: 03

**What to build:** The **Board** gets two rows of five **Card Slots**, the **Enemy**'s row above the player's, laid out to fit 1280×720 with **Minions** shown at about 55% scale.
- Dragging a Knight into an empty slot in the player's row spends 2 **Energy** and places the **Minion**, showing its live **Attack** and **Health**.
- Wrong slots spring back: occupied slots and the **Enemy** row.
- When the player's row is full, **Minion** **Cards** are greyed out.
- The **Card Slot** no longer tracks whether it's occupied; the `Battle` **Board** does.

## Acceptance criteria
- [x] `Battle` places a **Minion** from **Hand** into a chosen empty slot on its owner's row, creating a `MinionState` with its printed **Attack** and **Health**.
- [x] Occupied slots, a full row and the opponent's row are rejected.
- [x] The scene shows five **Card Slots** per side, in the agreed layout.
- [x] A placed **Minion** shows current **Attack** and **Health** from its `MinionState`.
- [x] **Minion** **Cards** grey out when the player's row is full.
- [x] The **Card Slot** holds no occupancy state.

## Tests
- `test_minion_is_placed_into_chosen_empty_slot`
- `test_placed_minion_has_printed_attack_and_health`
- `test_minion_into_occupied_slot_is_rejected`
- `test_minion_with_full_row_is_rejected`
- `test_minion_onto_enemy_row_is_rejected`
- `test_placing_minion_does_not_change_card_resource`

## Playtest
1. Drag a Knight into the middle slot of your row. It sits there at board size showing 3/3, and **Energy** drops by 2.
2. Drag another Knight onto the occupied slot, then onto the **Enemy** row. Both spring back.
3. Fill all five slots over a few **Turns**. Further Knights are greyed out.
4. Check that both rows, the **Hand**, **Heroes** and counters all fit on screen without overlapping.

## Notes
- **Only 3 Knights in a starting Deck**, and placed Minions never return to it, so a full row can't happen in normal play yet. Playtest step 3 needs a temporary Deck edit; the rule is covered by `test_minion_with_full_row_is_rejected`.
- **`BattleTarget.slot` is a constructor**, so the field it sets is `slot_index`.
- **`card_played` now carries its target**, so the controller knows which Card Slot a placed Minion went to.
- **`MinionData.needs_target()` is true:** a Minion's target is the Card Slot it's played into.
- **The placed Minion's view is the Hand Card itself**, moved into the slot at 55% scale with its collision off. Attacks (ticket 06) will need it back on.
- **Layout constants live in code:** `PlayerHand.HAND_Y_POSITION` (560), `BattleController.BOARD_SCALE` (0.55) and `BOARD_BOTTOM_Y` (390, the Block Spell drop line). Moving the rows in the editor may need `BOARD_BOTTOM_Y` to move too.
