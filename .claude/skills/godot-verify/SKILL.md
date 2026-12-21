---
name: godot-verify
description: Check that the Godot project still loads, parses and runs after a change: locate the Godot 4 binary, run it headless, and read the errors. Use after editing any .gd, .tscn, .tres or project.godot file.
---

# Godot verify

Agents can't see the game, so check everything a headless run can catch, and leave feel and visuals to the user's playtest.

## 1. Find Godot

Try in order, and use the first that prints a 4.x version: `$GODOT`, `godot`, `godot4`, `flatpak run org.godotengine.Godot`. Check with `--version`. If none works, ask the user for the path (suggest they set `GODOT` in their shell) and say verification was skipped. Never install Godot yourself.

## 2. Checks (from the repo root)

```bash
# Re-import assets and build the class cache (needed after adding class_names or assets)
"$GODOT" --headless --path . --import

# Parse-check one script
"$GODOT" --headless --path . --check-only --script res://Scripts/<file>.gd

# Run the main scene for a few frames and quit
"$GODOT" --headless --path . --quit-after 120

# Run the GdUnit4 suite (exit code 0 = all passed; reports go to reports/)
addons/gdUnit4/runtest.sh --godot_binary "$GODOT" --headless --ignoreHeadlessMode -a res://test
```

To run a specific scene instead: `"$GODOT" --headless --path . res://Scenes/<Scene>.tscn --quit-after 120`.

Skip the GdUnit4 run only if `test/` doesn't exist yet. If `addons/gdUnit4` is missing (it's committed, see ADR 0004, so that means the checkout is broken), say so and ask the user; don't install it yourself. See the `tdd` skill for writing tests.

### One-off behaviour checks

To exercise code a plain run doesn't reach (e.g. drawing a card needs a click), write a throwaway `extends SceneTree` script **outside the repo** (in a scratch directory) and run it with `"$GODOT" --headless --path . -s /abs/path/check.gd`. Do the work in `_process()` on the first frame, not in `_initialize()`: the tree isn't running yet there, so `_ready()` and `@onready` vars haven't fired. Return `true` from `_process()` to quit. Always wrap runs in `timeout`, since a script error stops the script but leaves Godot running.

## 3. Read the output

Treat any `SCRIPT ERROR`, `Parse Error`, `ERROR:` or `Invalid` line as a failure, plus `WARNING:` lines from files you touched. Report what you ran and the result. If a check could not run, say so plainly: never report an unverified change as working.

## 4. Hand-edited scene and resource files

When editing `.tscn` / `.tres` text directly: keep `uid://` references matching the target's `.uid` / `.import` file, keep `ext_resource` ids unique, and run `--import` afterwards. Prefer telling the user to make large scene edits in the editor.

**Never touch the uid system from a `-s` script.** `ResourceSaver.set_uid()`, and saving new resources with `ResourceSaver.save()` from a script run with `-s`, can rewrite `.godot/uid_cache.bin` from an incomplete picture. Entries go missing, and the editor's Run then fails with "Couldn't detect whether to run the editor, the project manager or a specific project", because the main scene's uid no longer resolves. To give a new `.tres` a uid, generate one (`ResourceUID.id_to_text(ResourceUID.create_id())` printed from a script is fine) and write it into the file header and `ext_resource` lines by hand. Also avoid headless runs while the user has the editor open; the editor keeps its own copy of the cache in memory.

If the cache is already broken: ask the user to close the editor, delete `.godot/uid_cache.bin`, run `--import` to rebuild it, then check the main scene resolves and runs.
