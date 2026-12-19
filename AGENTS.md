# Slay the Stone

A 2D card game built with **Godot 4.7** and GDScript. Cards are drawn from a **Deck** into the **Hand** and dragged onto **Card Slots**; each card is a **Spell** or a **Minion**.

## How we work

Non-trivial changes go through an approval-gated process. Run `/feature-flow` to start a feature or see where one is:

1. **Discuss**: `/grill-with-docs` interviews the user until the idea is clear, updating `GLOSSARY.md` and `docs/adr/` as decisions land.
2. **Design**: `/game-design` writes `docs/features/<slug>/design.md` (rules, edge cases, feel, Godot scene/resource shape).
3. **Requirements**: `/to-prd` writes `docs/features/<slug>/prd.md`, including how each part will be verified.
4. **Tasks**: `/to-tickets` breaks the PRD into vertical-slice tickets under `docs/features/<slug>/tickets/`.
5. **Build**: `/implement-ticket <NN>` does one ticket, verifies it, and waits for the user's playtest before committing.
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
- `addons/`: editor plugins. **Gitignored**, so nothing the game needs at runtime (or a test framework other contributors need) may live only here without discussing it first.

## GDScript conventions

- Static typing everywhere: typed vars, parameters and return types (`-> void`).
- Every script that is referenced elsewhere gets a `class_name`.
- Tabs for indentation; format with the GDQuest GDScript formatter.
- Node references via `@onready var x: Type = $Path`, not repeated `$Path` lookups.
- Data lives in `Resource` subclasses with `@export` fields; scenes display it. Reference assets as typed exports (`Texture2D`), not path strings.
- Prefer signals for children talking to parents; avoid `get_parent()` reaches in new code.
- Don't mutate shared `.tres` resources at runtime; `duplicate()` first.
- Remove the editor's placeholder `_process`/`_ready` stubs when they do nothing.

## Verifying changes

After editing `.gd`, `.tscn`, `.tres` or `project.godot`, use the `godot-verify` skill: headless import, parse checks and a short headless run. Visuals, input and game feel can't be checked headlessly; give the user playtest steps instead. Never say a change works if it wasn't verified; say what was and wasn't checked.

Prefer making larger scene-tree changes in the Godot editor. When hand-editing `.tscn`/`.tres`, keep `uid://` references and `ext_resource` ids consistent.

## Git

Commit only after the user approves a ticket's playtest, one commit per ticket: `<feature-slug> #NN: <title>`. Don't push unless asked.
