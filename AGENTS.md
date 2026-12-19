# Slay the Stone

A 2D card game built with **Godot 4.7** and GDScript. Cards are drawn from a **Deck** into the **Hand** and dragged onto **Card Slots**; each card is a **Spell** or a **Minion**.

## How we work

Non-trivial changes go through an approval-gated process. Run `/feature-flow` to start a feature or see where one is:

1. **Discuss**: `/grill-with-docs` interviews the user until the idea is clear, updating `GLOSSARY.md` and `docs/adr/` as decisions land.
2. **Design**: `/game-design` writes `docs/features/<slug>/design.md` (rules, edge cases, feel, Godot scene/resource shape, and what will be unit tested).
3. **Requirements**: `/to-prd` writes `docs/features/<slug>/prd.md`, including the agreed test seams and playtest steps.
4. **Tasks**: `/to-tickets` breaks the PRD into vertical-slice tickets under `docs/features/<slug>/tickets/`, each with its tests.
5. **Build**: `/implement-ticket <NN>` does one ticket test-first (`tdd`), verifies it, and waits for the user's playtest before committing.
6. **Review**: `/review-changes` checks standards and spec separately.

Use `/prototype` for questions best answered by playing something.

**Approval gates are hard stops.** Finish a stage, summarise it, and wait for the user to approve before starting the next. Only the user marks a design or PRD `Status: approved`. Small fixes can skip stages, but say which ones and get agreement first.

## Docs

- `GLOSSARY.md`: the game's vocabulary. Use its terms in code, docs and tickets; avoid the synonyms it lists. Created lazily by `domain-modeling`.
- `docs/adr/`: architecture decisions. Read the ones touching your area before changing it, and flag any change that contradicts one.
- `docs/features/<slug>/`: `design.md`, `prd.md` and `tickets/NN-*.md` for each feature. This is the issue tracker.

## Project layout

- `main.tscn`: the main scene (CardManager, PlayerHand, Deck, InputManager, CardSlots)
- `Scenes/`: reusable scenes, PascalCase (`Card.tscn`, `Spell.tscn`, ...)
- `Scripts/`: one script per class, snake_case (`card.gd` → `class_name Card`)
- `Cards/`: one `.tres` card definition per card (a `CardData` subclass)
- `Assets/`: images
- `test/`: GdUnit4 test suites, mirroring `Scripts/` (`test/<name>_test.gd`)
- `addons/`: editor plugins, including GdUnit4. **Gitignored**, so nothing the game needs at runtime may live only here without discussing it first.

## GDScript conventions

- Static typing everywhere: typed vars, parameters and return types (`-> void`).
- Every script that is referenced elsewhere gets a `class_name`.
- Tabs for indentation; format with the GDQuest GDScript formatter.
- Node references via `@onready var x: Type = $Path`, not repeated `$Path` lookups.
- Data lives in `Resource` subclasses with `@export` fields; scenes display it. Reference assets as typed exports (`Texture2D`), not path strings.
- Prefer signals for children talking to parents; avoid `get_parent()` reaches in new code.
- Don't mutate shared `.tres` resources at runtime; `duplicate()` first.
- Remove the editor's placeholder `_process`/`_ready` stubs when they do nothing.

## Testing

Game logic is unit tested with **GdUnit4**, and testing is planned from the design stage onward, not bolted on after.

- **Design for testability.** Battle rules and state (Energy, drawing, Damage, Block, Attacks, win/loss, Enemy decisions) live in plain classes or Resources that run without a scene. Scenes display that state and turn input into calls on it. If a rule can only be checked by clicking through a scene, the design needs changing.
- **Every design names its test seams**, every PRD agrees them with the user, and every ticket's acceptance criteria say which tests prove it.
- **Test-first** with the `tdd` skill: one failing test, then the code to pass it.
- **Playtests cover the rest**: input, drag-and-drop, animation and feel can't be tested headlessly.
- Run all tests: `addons/gdUnit4/runtest.sh --godot_binary "$GODOT" --headless --ignoreHeadlessMode -a res://test`. All tests must pass before a ticket is handed over for playtest.
- **Setup**: GdUnit4 (6.2.0) is not in git (`addons/` is ignored; see ADR 0002). On a new machine, install it from the Godot editor's AssetLib tab (search "gdUnit4") or from its GitHub releases into `addons/gdUnit4/`, and set `GODOT` to the Godot 4.7 binary.

## Verifying changes

After editing `.gd`, `.tscn`, `.tres` or `project.godot`, use the `godot-verify` skill: headless import, parse checks, the GdUnit4 suite and a short headless run. Visuals, input and game feel can't be checked headlessly; give the user playtest steps instead. Never say a change works if it wasn't verified; say what was and wasn't checked.

Prefer making larger scene-tree changes in the Godot editor. When hand-editing `.tscn`/`.tres`, keep `uid://` references and `ext_resource` ids consistent.

## Git

Commit only after the user approves a ticket's playtest, one commit per ticket: `<feature-slug> #NN: <title>`. Don't push unless asked.
