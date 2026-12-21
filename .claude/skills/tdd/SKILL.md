---
name: tdd
description: Test-driven development with GdUnit4. Use when building game logic or fixing a bug test-first, writing or changing tests under test/, or deciding where tests should go.
---

# Test-driven development (GdUnit4)

TDD is the red → green loop. This skill is what makes the loop produce tests worth keeping. Read `GLOSSARY.md` first so test names use the game's vocabulary, and respect ADRs in the area.

## What a good test is

A test checks **behaviour through a public interface**, not implementation details, and reads like a rule of the game: `test_block_absorbs_damage_before_health`, `test_minion_cannot_attack_on_turn_it_is_placed`. It survives refactors because it doesn't care how the code is structured inside.

## Seams: where tests go

A **seam** is the public boundary you test at. **Only test at seams agreed in the PRD** (or with the user, if there's no PRD). In this game the best seams are usually:

- **Battle rules and state**: plain classes or Resources that own the rules (Energy, drawing, Damage, Block, Attacks, win/loss) and can run with no scene. Most tests belong here.
- **Data**: `.tres` Cards loading with the right values and body scene.
- **Scenes**, only where a scene's own behaviour matters (it shows the right numbers for its data, it emits a signal). Use GdUnit4's `scene_runner`, and keep these few.

Input, drag-and-drop, animation and feel are **playtest** territory: Godot doesn't deliver input events in headless mode.

If logic you need to test is buried in a scene script, that's a design smell: propose moving it into a rules class rather than testing through the scene.

## Writing tests

- Location: `test/`, mirroring `Scripts/` (`Scripts/battle.gd` → `test/battle_test.gd`). Each file `extends GdUnitTestSuite`; each test is `func test_<behaviour>() -> void`.
- Assertions: `assert_int(x).is_equal(3)`, `assert_bool(...)`, `assert_str(...)`, `assert_array(...)`, `assert_object(...)`, `assert_signal(...)`.
- Free what you create: `auto_free(Node.new())` for nodes; anything left over is reported as an orphan, which counts as a failure to fix.
- Expected values come from the rules (the design or PRD), written as literals: never recompute them the way the code does.
- Don't mock collaborators inside the rules model. Use real objects; build small test Decks and Cards in the test instead of loading the game's real ones when the test is about a rule, not a card.
- Seed or inject randomness (shuffles) so tests are deterministic.

## Anti-patterns

- **Implementation-coupled**: reaches into private vars or node paths, or asserts call order. It breaks on refactor with no behaviour change.
- **Tautological**: the expected value is computed the same way as the code, so it can't fail.
- **Horizontal slicing**: writing all the tests first, then all the code. Work one test → one implementation at a time.

## Rules of the loop

1. **Red**: write one failing test for the next behaviour and run it; watch it fail for the right reason.
2. **Green**: write only enough code to pass it.
3. Repeat. Refactoring belongs to review, not the loop.

## Running

```bash
addons/gdUnit4/runtest.sh --godot_binary "$GODOT" --headless --ignoreHeadlessMode -a res://test
```

Narrow `-a` to one file while looping (`-a res://test/battle_test.gd`); run all of `res://test` at the end. Exit code 0 means everything passed. Reports land in `reports/` (gitignored).
