# 08: Feel pass and layout tuning

Status: ready
Blocked by: 07

**What to build:** Make the **Battle** feel good.
- **Cards** animate from **Deck** to **Hand** when drawn, and from **Hand** to **Discard Pile** at end of **Turn**.
- **Hand** **Cards** enlarge on hover.
- The **Turn** banner animates in and out.
- **Health**, **Block** and **Energy** counters tick when they change.

Then tune the layout and pacing at 1280×720, and do a full run through the PRD's playtest steps. No rule changes.

## Acceptance criteria
- [ ] Draw and discard animations, hover enlarge, banner animation and counter ticks are all in.
- [ ] Hovering across overlapping **Hand** **Cards** always highlights the **Card** under the cursor. (Found in 01: every **Hand** **Card** has the same `z_index`, so the existing "topmost **Card**" check ties and picks one arbitrarily. Give each **Card** a stacking order by its **Hand** position, and restore it after a highlight.)
- [ ] Animations never block or reorder `Battle` state changes. The views catch up to the model.
- [ ] All 10 PRD playtest steps pass at 1280×720.
- [ ] The GdUnit4 suite is still green, with no orphans.

## Tests
- No new unit tests (no rule changes). The full suite must pass.

## Playtest
1. Run the PRD's 10 playtest steps end to end.
2. Note anything that feels slow, cramped or unclear, and tune it in this ticket.

## Notes
