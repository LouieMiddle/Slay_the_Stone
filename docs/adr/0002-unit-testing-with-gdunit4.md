# Unit testing with GdUnit4, installed per machine

Game rules are unit tested with GdUnit4 (6.2.0), run headless from the command line, and designs keep rules in scene-free classes so they can be tested that way. The addon is not committed: `addons/` stays gitignored, and each machine installs GdUnit4 itself (see `AGENTS.md` → Testing), which keeps third-party plugin code out of the repo at the cost of a setup step and versions that can drift between machines.

## Considered options

- **GUT** as the test framework. Rejected: GdUnit4 was already evaluated and installed, and its fluent assertions, scene runner and signal assertions cover what the Battle needs.
- **Committing `addons/gdUnit4/`** (516 files, 2.7 MB) so a fresh clone can run tests immediately. Rejected for now in favour of keeping `addons/` out of git; revisit if CI or other contributors arrive.
