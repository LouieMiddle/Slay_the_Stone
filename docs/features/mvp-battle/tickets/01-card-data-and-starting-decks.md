# 01: Card data and starting Decks

Status: done
Blocked by: None

**What to build:** Prefactor the **Card** data so the **Battle** can use it.
- Every **Card** has a **Cost** shown on it.
- **Spells** have **Damage** and **Block** values. Rename the Spell field `attack` to `damage`.
- Guard exists.
- The player's and **Enemy**'s starting **Decks** are `DeckList` resources: 4× Slash, 3× Guard, 3× Knight. They replace the hard-coded card enum and lookup tables in the **Deck** script.

Click-to-draw still works, now drawing from the player's starting **Deck** list.

## Acceptance criteria
- [x] **Card** data has a **Cost**, editable in the Inspector.
- [x] Slash: Spell, Cost 1, 6 Damage. Guard: Spell, Cost 1, 5 Block. Knight: Minion, Cost 2, 3 Attack / 3 Health.
- [x] The player and **Enemy** starting **Deck** lists each hold 4 Slash, 3 Guard and 3 Knight.
- [x] The **Deck** draws from the player's starting **Deck** list; the enum and lookup tables are gone.
- [x] **Cards** show their **Cost**, and Spell text reflects **Damage** and **Block**. For example, Guard shows only its **Block**, not "Deal 0 damage".

## Tests
- `test_starting_decks_have_agreed_counts`: both **Deck** lists hold 4/3/3 of the right **Cards**.
- `test_card_values_match_design`: Slash, Guard and Knight load with the agreed **Cost**, **Damage**, **Block**, **Attack** and **Health**.
- `test_spell_needs_target_only_with_damage`: Slash needs a target; Guard doesn't.

## Playtest
1. Run the game and click the **Deck** repeatedly. Ten **Cards** come out (4 Slash, 3 Guard, 3 Knight), each showing its **Cost**.
2. Guard's text mentions only **Block**, and Slash's mentions only **Damage**.

## Notes
- **Guard has no art yet:** there's no shield image in `Assets/`, so its picture is blank.
- **New `.tres` uids were written by hand.** An earlier attempt to register them from a headless script broke the uid cache, and the editor's Run failed. It was fixed by rebuilding the cache, and `godot-verify` now warns against doing this.
- **Hover fix:** Godot's text labels block mouse hover by default. The **Card**'s text labels and body containers now ignore the mouse, so hovering over **Card** text works.
- **Hover between overlapping Cards** can still pick the wrong **Card**, because **Hand** **Cards** all share a `z_index`. That fix is moved to ticket 08.
- **Spell text** is now built from its effects ("Deal 6 damage.", "Gain 5 block.").
