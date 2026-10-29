# Prioritized roadmap — 2026-10-19

**Status convention:** `Source implemented` does not mean `Godot-verified`. This repository is a runtime-unverified source candidate until the acceptance gate passes.

## P0 — Mandatory Godot 4.7.2 release gate (OPEN)

1. Install official **Godot 4.7.2 Stable standard** on Linux; `./tools/test.sh` must finish both headless integration suites with exit code 0. Fix all compiler, API, signal/scene and runtime errors across files, not just the first failure.
2. Run the actual F5 project in the graphical engine; test creating/selecting/dragging a star, planet and moon; nested orbital motion, Play/Pause/Step/Reset/Speed, zero default motion, orbit cycle rejection.
3. Verify editable terrain meshes, star light/colors, shell settings, theme preview/save/restart, custom input, inspector controls at common resolutions.
4. Verify save/restart/load of representative v2 universe and v1 migration, including terrain and orbital precision; corrupt input must not alter the world.
5. Collect exact engine build/OS/test logs, known defects and performance baseline in `docs/TEST_RESULTS.md`, then revise `docs/STATUS.md`.

## P1 — Source added, awaiting runtime gate

- `Source implemented`: v2 celestial data with ID/metadata/tags, orbit relationships and validation, Kepler solver, explicit simulation controls, atmosphere shell, star intensity, persistence, basic generator and themes.
- `Source implemented`: planet-focused sculpt mode, Raise/Lower/Smooth/Flatten, generator protection and undo/redo snapshots.
- `Needs validation / correction`: inspector per-value callbacks, camera state transitions, event propagation during open dialogs, nested orbit consistency at extreme parameters, material/shader appearance in Compatibility renderer.

## P2 — Real planet editor and robust editing

- Separate hierarchical Universe → Planet → Region → Local modes, context-specific tools, origin management, chunked/LOD surface data.
- Triangle-accurate surface picking, interpolated brush strokes, real flatten to user-selected target, configurable falloff/symmetry, terrain erosion, biome/material/ocean layers, edit history as compact deltas.
- Explicit orientation/translation gizmos, axis snapping, local/world mode, frame-selection improvements, configurable per-device bindings.
- Schema migration tests/fuzz tests, atomic saves/backups, project asset bundles, robust metadata serialization and invalid-state protection in every mutation path.

## P3 — Procedural generation system

- Graph/data pipeline for noise, distributions, placement, weighted choices, templates, seeds and constraints.
- Non-destructive preview/regenerate/bake layers with ownership and user-edit protection.
- Deterministic chunk-boundary generation, terrain streaming and scalable persistence.

## P4 — Physical/fantasy simulation

- Optional orbital dynamic mode with stable integrators and units, collision handling, constraints, gravity presets, orbit paths/trails and conservation diagnostics.
- Atmospheric/thermal/water/biome/weather simulation as opt-in modules.

## P5 — Assets, ecosystems and extensibility

- Templates and external `.glb`/Blender asset workflow; internal modeling tools iteratively.
- Data-driven creatures, plants, populations, food chains, habitat systems, behaviors and graph-based authorable rules.
- Performance profiling before selecting native C++ GDExtension; avoid premature rewrite.

**Do not mark any P0 task complete from static-only evidence.**
