# 05: Placing Minions on the Board

Status: ready
Blocked by: 03

**What to build:** The **Board** gets two rows of five **Card Slots**, the **Enemy**'s row above the player's, laid out to fit 1280×720 with **Minions** shown at about 55% scale.
- Dragging a Knight into an empty slot in the player's row spends 2 **Energy** and places the **Minion**, showing its live **Attack** and **Health**.
- Wrong slots spring back: occupied slots and the **Enemy** row.
- When the player's row is full, **Minion** **Cards** are greyed out.
- The **Card Slot** no longer tracks whether it's occupied; the `Battle` **Board** does.

## Acceptance criteria
- [ ] `Battle` places a **Minion** from **Hand** into a chosen empty slot on its owner's row, creating a `MinionState` with its printed **Attack** and **Health**.
- [ ] Occupied slots, a full row and the opponent's row are rejected.
- [ ] The scene shows five **Card Slots** per side, in the agreed layout.
- [ ] A placed **Minion** shows current **Attack** and **Health** from its `MinionState`.
- [ ] **Minion** **Cards** grey out when the player's row is full.
- [ ] The **Card Slot** holds no occupancy state.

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
