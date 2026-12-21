# Unit testing with GdUnit4, committed with the project

Game rules are unit tested with GdUnit4 (6.2.0), run headless from the command line, and designs keep rules in scene-free classes so they can be tested that way. The addon is committed at `addons/gdUnit4/`, so a fresh clone can run the tests without any setup beyond pointing `GODOT` at the Godot 4.7 binary. Everyone runs the same version, and upgrades happen in a commit. The cost is about 3 MB of third-party plugin code in the repo. Other editor plugins under `addons/` are still gitignored unless we agree otherwise.

## Considered options

- **GUT** as the test framework. Rejected: GdUnit4 was already evaluated and installed, and its fluent assertions, scene runner and signal assertions cover what the Battle needs.
- **Installing GdUnit4 per machine** with all of `addons/` gitignored. This was ADR 0002, and we dropped it for the MVP. It kept plugin code out of the repo, but every new machine needed a manual install step, and versions could drift between machines.
