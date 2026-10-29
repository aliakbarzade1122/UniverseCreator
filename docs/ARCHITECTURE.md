# Architecture — revision 0.2 (source, unverified in Godot)

## Dependency map

```text
project.godot → scenes/main/main.tscn → UniverseGame
                                       ├── EditorUI → AppearanceSettings (user palettes)
                                       ├── InputBindings (user shortcuts)
                                       ├── OrbitCamera (view, ray projection)
                                       ├── EditHistory (bounded snapshot transactions)
                                       ├── UniverseStore (v1/v2 JSON boundary, validation)
                                       │   └── TerrainTopology (shared icosphere)
                                       ├── GravitySolver (optional free-body integrator)
                                       ├── OrbitSolver (parent-before-child Kepler path)
                                       └── CelestialBody (3D view and terrain data)
                                           └── TerrainTopology (642 directions)
```

`UniverseGame` orchestrates bodies, selection, mouse editing, simulation state and transactions. Data is held in each `CelestialBody.data` dictionary; its `Node3D` transform plus `PackedFloat32Array` elevations are synthesized by `get_data()` for snapshots. This remains a **transitional architecture**, not a full ECS/component model. `EditorUI` sends operations to the game rather than mutating the scene directly.

## Data schema v2

`UniverseStore` validates *all objects* before replacing the world. Stored body fields: id/name/type, tags/metadata, position/rotation, radius/mass, fixed/velocity/spin, color, light intensity, atmosphere descriptors, serialized spherical terrain, edit-dirty status, procedural seed/amplitude/applied flag, and orbit descriptor. Parent references use persistent integer IDs, and invalid/missing references or cycles reject the document. `v1` reader migrates the original object fields/terrain to v2 defaults. The full precision JSON output avoids extra serialization rounding, but standard Godot 3D transforms do not supply universe-wide double precision.

## Simulation

No simulation occurs on creation; initial `running = false` and `gravity_scale = 0`. `GravitySolver` integrates velocity and opt-in gravitational acceleration only for nonfixed free bodies, while `OrbitSolver` positions prescribed orbiting bodies via Kepler's eccentric anomaly, after evaluating parents recursively. Spin operates for every body independently. Each `Step` advances `0.1 * speed` simulated seconds without playing; `Reset` restores a snapshot from before playing/stepping. A model edit clears that checkpoint. Dynamic n-body orbits, perturbed motion and conservation are not implemented.

## Geometry / rendering / planet-mode scope

A shared icosphere has 642 elevation samples. `CelestialBody` regenerates its mesh on sculpt/generate, and stores heights instead of visual-only displacement. Flatten targets the nearest vertex's height at stroke start. Generator uses seeded pseudo-random heights and three deterministic neighbor-blending iterations; regenerate forces replacement, otherwise manual edits are protected. `Enter Planet` is a scoped camera/selection/tool mode, **not** an independently loaded regional scene. The star material is emissive and drives an OmniLight3D; planet atmosphere is a separate translucent `SphereMesh` shell. These are visuals, not atmospheric physics.

## UI and persistence

`EditorUI` provides two-row toolbar, contextual inspector, object list, brushes, dialogs and key capture. `AppearanceSettings` owns editable named palettes in `user://appearance.json` and applies colors to UI, selection/status and the world background. Active theme palette is included in the versioned universe JSON, allowing a project to carry its colors. Bindings live in `user://bindings.json` and are independent of a universe. `EditHistory` remains whole-state snapshots (24 entries). These runtime interactions are **not yet engine-verified**.

## Technical constraints and future direction

Godot 4.7.2 Stable standard GDScript is the target; Compatibility renderer and no native build. The 128-body cap and fixed-resolution terrain limit memory/CPU load. Production-scale editor should split data entities from views, implement a floating-origin hierarchy, stream terrain patches and switch history to command/delta storage. Every new persistent field must have schema migration, validation and save/restore tests.
