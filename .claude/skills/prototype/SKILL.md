---
name: prototype
description: Build a throwaway Godot prototype scene to answer one design question ("does this rule feel right?", "what should this look like?"). Use when talking a question through won't settle it and playing something will.
---

# Prototype

A prototype is **throwaway code that answers one question**. Write the question down first, at the top of the prototype script.

## Rules

1. **Throwaway and clearly marked.** Put it under `Prototypes/<question-slug>/` with its own scene. Don't change production scenes or scripts to support it; copy what you need.
2. **Trivial to run.** One scene the user opens and presses F6 on. Tell them which.
3. **Logic questions:** drive the rules from `_ready()` or key presses and `print()` the full relevant state after every action, so the user can see what changed.
4. **Look-and-feel questions:** build a few variants side by side, or switch between them with number keys, with a label naming the current variant.
5. **Skip the polish.** No tests, no error handling beyond what makes it run, no abstractions.
6. **Capture it.** When the question is answered, record the verdict in `design.md` (or the ticket), commit the prototype to a `prototype/<slug>` branch, and delete it from the working branch. Only the validated decision goes into the real code.
