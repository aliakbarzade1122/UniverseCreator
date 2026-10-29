# Development status — 2026-10-19 (revision 0.2)

## Release status: NOT RUNTIME-VERIFIED

The source code was modified and the offline source-check scripts executed successfully. **Godot 4.7.2 Stable is not installed in this execution environment.** The engine importer, GDScript compiler, headless workflow scripts, scene rendering, mouse/keyboard UI, and exported application were **not run**. Their outcome is **UNKNOWN**. Consequently this revision is an **untested Godot source candidate**, not a claimed working game release.

## Implemented in source; engine execution pending

| System | Source changes | Evidence level |
| --- | --- | --- |
| Startup and five celestial kinds | Existing `main.tscn`, `game.gd`, `celestial_body.gd` retained | Offline path checks only |
| Versioned data model | `universe_store.gd`: v2, ID validation, orbit schema, child reference/cycle validation, old v1 migration, full-precision JSON | Static audit passed; no file round trip in engine |
| Simulation controls | Paused by default, gravity default 0, play/pause/step/reset/speed, fixed star flag | Static audit passed; no runtime checks |
| Stable hierarchical orbit paths | `orbit_solver.gd`: parent-before-child dependency traversal, eccentric anomaly solving, retrograde, time scaling | Static audit passed; not executed in Godot |
| Inspector/orbit UX | Parent selector, physical properties, contextual star/planet/moon sections, derived orbit position, planet edit entry | Source references checked; GUI not tested |
| Surface editing | Existing raise/lower/smooth plus flatten-to-stroke contact elevation; `terrain_dirty` protection | Static audit only; mouse/mesh changes not observed in engine |
| Deterministic procedural seed | `celestial_body.gd`: seeded RNG plus smoothed vertex heights, explicit replace and undo integration | Static audit only; determinism test authored, not executed |
| Visual star/atmosphere | Star light color/intensity and translucent atmosphere shell | Static audit only; no render comparison |
| Themes | `appearance.gd`: two presets, color editing, named copies, on-disk user preferences; `theme_palette` in v2 save | Static audit only; persistence test authored, not executed |
| Editor history | Existing transaction snapshots retained; generation/orbit/atmosphere edits covered, delete detaches children | Static audit only; new integration script authored |
| Input mapping | Existing configurable controls retained; added invalid-binding and collision guard | Static audit only; no input events dispatched in engine |

## Tests actually executed

- `python3 tests/source_check.py` — **PASS**, basic structural/path/module/dispatcher assertions. **Not a GDScript compiler.**
- `python3 tests/audit_test.py` — **PASS**, v2 architectural wiring/source assertions. **Not an execution test.**
- `./tools/test.sh` — **PASS offline checks**, then **SKIP runtime** because `godot`/`godot4` unavailable. Full command output recorded in `docs/TEST_RESULTS.md`.

## Unexecuted tests / release blockers

- [ ] Install Godot **4.7.2 Stable, standard non-.NET**, import `project.godot`, and confirm zero parse/type/API/runtime errors.
- [ ] Run `tests/workflow_test.gd` in that engine; fix any failures and repeat.
- [ ] Run `tests/v2_workflow_test.gd` in that engine; fix any failures and repeat.
- [ ] F5 graphical startup, UI layout at 1440×900 and 1280×800, validate inspector editing/selection/drag/zoom/pan, no unexplained motion.
- [ ] Create Star → Planet → Moon via actual GUI, configure nested orbits, observe play/pause/step/speed/reset.
- [ ] Visually verify star emission/color, illumination of other bodies and atmosphere opacity/thickness.
- [ ] Enter/exit planet surface mode; raise/lower/smooth/flatten, undo, inspect geometry; verify mouse hit tests and brush preview.
- [ ] Generate seeded terrain twice; confirm reproducible surface, protection from accidentally replacing manual edits, undo.
- [ ] Save a live universe, close/relaunch editor, load from disk; compare exact stored IDs, orbit settings, phases, terrain, appearance and fixed/star properties.
- [ ] Verify existing v1 files migrate without terrain/velocity loss; malformed files must leave loaded project unchanged.
- [ ] Change theme, save custom theme, restart engine, verify palette and selection; test conflicting keyboard/mouse bindings and persistence.
- [ ] Test multiple body counts, performance, window resizing, Godot output/log warnings.
- [ ] Export a native build only once the full runtime gate passes.

## Explicitly incomplete / unsupported

- **Dedicated planet editor:** only scoped surface-edit/focus mode exists; no planet/region/local multi-scale hierarchy or chunked detail editing. No deep terrain LOD.
- **Terrain:** 642-vertex heightfield only; no accurate triangle-ray picking, brush interpolation, erosions, caves, high-resolution meshes, biome/material painting, water/oceans or advanced terrain undo deltas.
- **Planet physics:** mass and free-body gravity are in fictional units; prescribed orbits are kinematic, not n-body derived. No collision/contact physics, advanced real-world gravity, rotational inertia, or atmosphere/climate effects.
- **Procedural generation:** deterministic basic heightfield only; no visual rule graph, templates, random distributions/constraints, ownership layers, preview vs bake, or frozen generated chunks.
- **Large universe:** no floating origin, multi-scale double-position coordinate transform, chunking or streaming; regular Godot `Vector3` world coordinates and 128-body cap.
- **Interaction:** drag-plane movement, manual rotate/scale, and inspector orbit fields; axis gizmos, snapping, local/world editing toggles, mouse hit precision, input controller and keyboard binding for Flatten remain planned.
- **Assets/life:** no Blender importer integration, modeling tools, ecosystems, fauna/flora/characters/behavior rules, or visual scripting.
- **Theme:** edits are immediately persistent but are not yet part of undo history; theme UI has basic custom named copies, not a complete theme asset manager.
- **Verification:** **No Godot runtime verification**, no visual QA, no executable build, no performance numbers.

See `docs/AUDIT.md` and `docs/ROADMAP.md` for architecture and next milestones.
