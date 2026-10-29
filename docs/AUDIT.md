# Baseline source audit and repair decisions — 2026-10-19

**Audit method:** inspected the entire supplied ZIP inventory (38 archive entries), both v2 specifications, the archived v1 prompt, `project.godot`, README, existing docs, main scene, all nine original scripts and two original test scripts, plus shell tools. Source files were inspected rather than relying on the former STATUS claims. The original offline checker was executed before modifications. The environment had no Godot engine, so baseline and post-change engine errors cannot be exhaustively enumerated.

## Source-level defect classes and actions

| Area | Baseline observation | Action in revision 0.2 |
| --- | --- | --- |
| Simulation | `running` boolean toggled gravity; default gravity multiplier 1 attracted all free objects with no explicit relation | Default gravity off; explicit Play/Pause, Step, speed and Reset; fixed stars |
| Data model | Flat dict with minimal transform/mass; no physical/orbit parent semantics | Versioned v2 body fields and orbit descriptors with referential validation |
| Relationships | No parent/child ID mapping; impossible planet/moon nested motion | Kepler solver resolves parent IDs recursively, cycle validator, detach orphans on delete |
| Persistence | JSON v1; no migration; `JSON.stringify` default numeric precision | Full-precision JSON v2, v1 migration, whole-document validation, theme/orbit/terrain fields |
| UI accuracy | Inspector displayed basic properties only; no orbit settings | Type-context fields, real callbacks, noneditable prescribed-orbit position, derived density label |
| Planet interaction | Sphere has terrain sculpt but no scoped planet editing context | Enter/exit planet camera mode and scoped object selection; not full regional editor |
| Terrain safety | Sculpt only; no generation provenance or guard | Deterministic seed-based heightfield; manual-dirty guard; explicit destructive regenerate |
| Star visual | Light color followed star color; no exposed intensity | Preserved star-color behavior and exposed light-energy control |
| Theme | Hard-coded UI colors, no theme preferences | Palette model, applied UI + background, user and project persistence |
| Keybinding persistence | A partially corrupt map could conflict with other default bindings | Extra complete-map collision validation; invalid binding rejection |
| Tool capture | Loop callback captured a non-specific `mode` variable | Per-iteration captured mode in tool buttons |
| Testing | Static checker only; prior release had no engine execution | Added offline audit and new Godot v2 workflow harness; marked engine unavailable |

## Remaining source risks

- Godot 4.7.2 parsing/API compatibility, renderer visual output, responsive UI and event handling remain **UNVERIFIED**, since the engine binary was unavailable.
- Several features remain tightly coupled to `UniverseGame`/`EditorUI`; deeper decomposition required for region-scale editor and rules.
- Planet mode is a camera and tool context, not full hierarchical multi-resolution editing.
- Terrain picking approximates a bounding sphere, not intersecting actual mesh triangles; dragging quickly may leave stamp gaps.
- Real atmosphere/ocean/material/biome simulation, asset workflow, ecology, procedural placement graphs and physical dynamics are not in the current source.
- UI interactions and source-level integration harness may reveal defects as soon as real engine tests run. All findings must be fixed and both tests rerun before claiming Godot compatibility.

## Dependency topology

See `docs/ARCHITECTURE.md` for full dependency map. In brief: `main.tscn` → `UniverseGame` → `{UniverseStore, CelestialBody, GravitySolver, OrbitSolver, EditHistory, OrbitCamera, InputBindings, EditorUI}`; `CelestialBody` and `UniverseStore` share `TerrainTopology`; `EditorUI` and `UniverseGame` access `AppearanceSettings`.

## Tests and evidence

- `tests/source_check.py` (original checker) — passed before changes and after changes.
- `tests/audit_test.py` — newly added, passed after changes.
- `tests/workflow_test.gd` — original harness, not executed.
- `tests/v2_workflow_test.gd` — newly written tests for nested orbits, no default movement, reset, terrain, generation, theme, serialization, migration, parent deletion, undo/redo, invalid state; not executed.

Read `docs/TEST_RESULTS.md` for the literal command results. No bug is reported as *Godot-runtime resolved* without execution.
