# Universe Creator — source project, revision 0.2 (unverified runtime)

**Don't play the universe. Create it.** A Godot-based universe creation sandbox. Starts with no bodies; the player creates and edits their own universe. This is a real editable `.godot` project, **not an exported executable**.

**Critical verification note (2026-10-19):** Godot was not installed or executable in the editing environment. Both offline Python checks ran successfully. Neither the updated GDScript nor the original Godot integration harness has been parsed/imported/executed by Godot 4.7.2, and the graphical UI has not been inspected in-engine. The project is **targeted at Godot 4.7.2 Stable, standard non-.NET Linux build**; compatibility is not yet runtime-certified. See `docs/STATUS.md` and `docs/TEST_RESULTS.md`. Do not treat unexecuted test scripts as passing tests.

## Run the actual project

1. Obtain **Godot 4.7.2 Stable, Standard** (not the .NET release) from the official [Godot 4.7.2 release archive](https://godotengine.org/download/archive/4.7.2-stable/).
2. In **Godot Project Manager**, select **Import** and browse to this folder's `project.godot` file, then choose **Import & Edit**.
3. Check the editor **Output** and **Debugger** tabs for parse or resource errors. Resolve these before treating the project as usable.
4. Press **F5** (top-right *Run Project*) to run. Alternatively, from the project root, run `./tools/run.sh` if the `godot` or `godot4` binary is on PATH.
5. The project uses the **Compatibility renderer**, GDScript, and no third-party packages, .NET, or GDExtension.

## Implemented in source (requires engine verification)

- Empty-universe entry; creation of stars, planets, moons, asteroids, and comets; IDs, names, colors, radius, spin, mass, and free velocity.
- Scene objects separated from versioned data; validated v2 JSON with historical v1 reader, stable identifiers, orbit-parent reference checks, cycle rejection, and terrain heights.
- Explicit simulation state: **paused by default**, **Play/Pause**, **Step 0.1 s × speed**, speed 0.05–20×, and **Reset** to pre-simulation checkpoint. Free-body gravity starts **OFF (0×)**; fixed stars stay fixed in the free-body integrator.
- Kinematic **Keplerian elliptical orbits**: assign a parent from the inspector, then adjust semi-major axis, eccentricity, inclination, phase, period, and direction. A moon can orbit a planet that orbits a star. Parent cycles are rejected. These are deterministic prescribed paths, *not* n-body orbital physics.
- Direct move/rotate/scale, orbit/pan/zoom camera, focus selection. For an orbiting body, position is read-only/derived; use orbit controls instead of free dragging.
- Editable spherical terrain: Raise, Lower, Smooth, and Flatten-to-initial-contact-height brushes; one undo transaction per stroke; 642 persistent directional elevations per body. **Enter Planet** focuses a selected planet/moon and scopes interaction to its surface; **Exit Planet** restores camera context. This is a focused editing **mode**, not a completed multi-scale/chunked planet editor.
- Seeded procedural terrain generation. Identical seed and amplitude produce the same vertex elevations; procedural generation does not overwrite manual sculpting unless **Replace terrain from seed** is explicitly chosen. Generate and Replace can be undone.
- Editable star color controls both visible emission and OmniLight3D color; star light power adjusts light energy. Planet/moon atmosphere controls affect a visible translucent shell (not a simulated atmosphere).
- Project/user appearance palettes: Deep Space/Amber presets, editable colors, custom named themes, immediate preview, user preference persistence, and theme palette included in project JSON.
- Undo/Redo snapshots for editing properties, object creation/deletion, orbit changes, terrain edits, and generation. Orbit children are detached when their parent is deleted. Customizable keyboard/mouse bindings remain stored in `user://bindings.json`.

**Important:** Every claim above describes implementation in source code and intended behavior, **not verified Godot runtime results**.

## Editing workflow

Create a **Star**, a **Planet**, then a **Moon** using the top bar. Select the planet from the left object list and, in the **Orbit / Relationship** inspector section, choose the star as parent; set a distance and period. Select the moon and choose the planet as parent. Select **Play** to advance phases or **Step** to advance a small fixed interval; **Pause** to edit and **Reset** to return to the last checkpoint. Free gravity remains off unless you deliberately increase the **Free gravity ×** control.

To sculpt a surface, select a planet or moon, click **Enter Planet**, choose Raise/Lower/Smooth/Flatten on the left, then click or drag the surface. In the inspector, set a generator seed and amplitude. **Generate (protect manual edits)** refuses to overwrite manually sculpted data; the separately labeled **Replace terrain from seed** action is destructive but undoable. Use **Save/Load** to exchange `.json` universe projects; loaded projects always start paused.

Theme editing: **Appearance** (top bar) → select or edit colors, or save a copy under a new name. The palette is saved in `user://appearance.json` and included with the universe project. Keyboard/mouse bindings: **Keys**.

## Keyboard/mouse controls

| Input | Action |
| --- | --- |
| P / T / M / A / C | Create planet / star / moon / asteroid / comet |
| Q / R / S | Move (Select) / Rotate / Scale |
| 1 / 2 / 3 | Raise / Lower / Smooth |
| Right drag / middle drag / wheel | Orbit camera / pan camera / zoom |
| Left drag | Select/move, rotate/scale or sculpt, according to tool |
| F / Delete | Focus / delete selected object |
| Space | Play / Pause |
| Ctrl+Z / Ctrl+Y | Undo / Redo |
| Ctrl+S / Ctrl+O | Save / Load |

Flatten and planet entry are available via UI; new shortcuts are not yet assigned. Input remapping currently covers keyboard and mouse (controller support is planned).

## Test workflow and release gate

Offline checks (available without Godot):

```bash
python3 tests/source_check.py
python3 tests/audit_test.py
```

With Godot **4.7.2 Stable** on PATH:

```bash
./tools/test.sh
# Explicit alternative:
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/workflow_test.gd
godot --headless --path . --script res://tests/v2_workflow_test.gd
```

`tools/test.sh` prints **SKIP** for engine tests if Godot is unavailable, and refuses other engine versions. **Passing offline checks is not equivalent to a passing runtime test.** A successful headless test is not a substitute for graphical interaction and rendering QA. Check `docs/STATUS.md` for outstanding acceptance gates.

## Save data and limits

Saved `.json` files use `schema_version: 2`, validated before the existing universe is replaced. Scene body transforms are serialized using Godot's full-precision JSON output. Old files using `version: 1` are upgraded on load by supplying defaults for new properties. For compatibility, v1 orbit relations, atmospheres, procedural metadata, and palettes cannot be reconstructed if they were absent from the source file; the original v1 terrain arrays are preserved. Projects store the applied theme name **and palette**, while the personal library of themes and keybindings is under Godot's `user://` folder.

The render/brush geometry is a fixed subdivision-3 icosphere; picking approximates spheres rather than actual deformed terrain. World position ultimately uses Godot's regular `Vector3` precision (no universe-scale floating-origin system). Prescribed orbits are fictional-unit authored motion; physical free-body gravity is optional and approximate. No export binary was generated. See `docs/ROADMAP.md` for missing full planet editing, erosion, layered generators, collisions, ecosystems, modeling, and asset import.

## Source layout

- `GAME_PROMPT_v2.md`, `EXECUTION_PROMPT_v2.md` — authoritative specifications; `GAME_PROMPT.md` is the earlier archived brief.
- `scenes/main/main.tscn`, `project.godot` — Godot entry point.
- `scripts/app/game.gd` — scene coordination, simulation state, transactions, editor modes.
- `scripts/universe/universe_store.gd` — schema v2, v1 migration and whole-document validation.
- `scripts/objects/celestial_body.gd` — view, star/atmosphere rendering, persistent terrain, generator.
- `scripts/simulation/orbit_solver.gd`, `gravity_solver.gd` — prescribed hierarchy and optional free gravity.
- `scripts/editor/` — camera, history.
- `scripts/input/` — key/mouse remapping.
- `scripts/ui/editor_ui.gd`, `appearance.gd` — contextual inspector, UI, theme data.
- `scripts/terrain/terrain_topology.gd` — fixed spherical topology.
- `tests/` — static checkers and **unexecuted Godot** integration scripts.
- `docs/` — architecture, source audit, status, test execution and roadmap.
