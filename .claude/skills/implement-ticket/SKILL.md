---
name: implement-ticket
description: Implement one ticket from docs/features/<slug>/tickets/, verify it in Godot, and hand it to the user to playtest before committing. Stage 5 of feature-flow.
disable-model-invocation: true
---

Implement exactly one ticket.

1. **Load.** Read the ticket the user named (ask if ambiguous) and state its title. Check every ticket it is blocked by is `Status: done`; if not, stop and say so. Read the PRD, `design.md`, `GLOSSARY.md` and relevant ADRs. Set the ticket to `Status: in-progress`.
2. **Plan briefly.** Before editing, list in a few lines which scenes, scripts and resources you'll touch. If that contradicts the PRD or an ADR, or the ticket turns out bigger than one context window, stop and discuss.
3. **Build test-first** with the `tdd` skill: for each test listed in the ticket, write it, watch it fail, then write the code to pass it. Then wire up the scenes. Follow the conventions in `AGENTS.md`. If a rule turns out to need a test the ticket didn't list, add it and mention it.
4. **Verify** with the `godot-verify` skill after each meaningful step and at the end, including the full GdUnit4 suite. Fix every error, warning, failure and orphan you introduced.
5. **Hand over for playtest.** Tell the user what changed (one line per file), which tests were added and that the suite passes, and give them the ticket's playtest steps. Stop and wait.
6. **On approval:** tick the acceptance criteria, add anything surprising under `## Notes`, set `Status: done`, and commit on the current branch with a message referencing the ticket (`<slug> #NN: <title>`). If the user reports a problem, fix it and go back to step 4.
7. Suggest the next ticket on the frontier (all blockers done). Don't start it.
