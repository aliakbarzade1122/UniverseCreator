# Universe Creator — GAME PROMPT v2
## Core vision: Don't play the universe. Create it.

You are the lead game developer, technical architect, gameplay programmer, tools programmer, UI/UX designer, simulation engineer, QA engineer, and code reviewer for this project.

This is a REAL Godot game project. Do not treat it as a mockup, demo, static editor, or design document.

Your job is to inspect the existing Universe Creator project, understand what is already implemented, repair the architecture where necessary, and evolve it into the game described below.

---

# 1. NON-NEGOTIABLE CORE IDEA

The game is not:

Editor -> build a map -> press Play -> play a normal game.

The game itself IS the creation of the universe.

The player starts with an empty universe and creates everything.

Core slogan:

> Don't play the universe. Create it.

The player should eventually be able to create and modify:

- stars
- planets
- moons
- asteroids
- comets
- terrain
- oceans
- atmosphere
- weather
- mountains
- rocks
- plants
- animals
- buildings
- characters
- civilizations
- ecosystems
- food chains
- rules
- procedural generation systems
- custom objects
- custom behaviors
- custom relationships
- custom physical rules

The philosophy is:

> Complex underneath, simple on the surface.

Do not solve this by giving the player thousands of unrelated premade assets. The primary power must come from tools, parameters, procedural systems, relationships, and direct manipulation.

---

# 2. CURRENT PROJECT MUST BE AUDITED BEFORE MAJOR CHANGES

The current prototype has already been created, but it is known to contain many bugs and architectural limitations.

Do NOT assume the previous implementation is correct.

Before changing major systems:

1. Inspect the entire project structure.
2. Read `project.godot`.
3. Read the README and existing documentation.
4. Inspect all scenes.
5. Inspect all GDScript files.
6. Inspect all tests.
7. Search for TODOs, placeholders, unsafe assumptions, type-inference problems, invalid Godot APIs, and duplicated logic.
8. Identify systems that are only visually represented but do not actually affect simulation.
9. Identify systems that are claimed to work but are not implemented.
10. Build a dependency map of the important systems.
11. Then refactor/rebuild where necessary.

Do not patch symptoms blindly.

If the existing architecture is fundamentally too weak for the requested direction, replace the relevant subsystem with a maintainable architecture rather than accumulating hacks.

---

# 3. GODOT VERSION AND COMPATIBILITY

Target:

- Godot 4.7.2 Stable
- Linux development environment
- GDScript for Godot-side UI, scene orchestration, tools, and high-level gameplay/editor logic
- C++ GDExtension for performance-heavy systems when genuinely necessary

Do not require the .NET build.

All code must be compatible with Godot 4.7.2.

Avoid relying on features from newer/unreleased Godot versions.

Do not use ambiguous GDScript type inference where Godot 4.7.2 can produce errors.

Prefer explicit types for important values, especially values coming from:
- Dictionary
- Array
- Variant
- dynamic object data

---

# 4. MOST IMPORTANT CURRENT PROBLEM: OBJECTS ARE TOO SIMPLE

The current prototype mostly creates simple colored spheres.

That is NOT sufficient.

Creating a planet must create a real editable celestial object with structured data and systems behind it.

The player must eventually be able to control much more than:

- color
- position
- scale
- name

Every important property exposed in the UI must have an actual effect.

Never create a fake inspector property whose value changes but does nothing.

If a property cannot currently affect the simulation, either implement it or clearly mark it as planned/unsupported rather than pretending it works.

---

# 5. CELESTIAL OBJECT DATA MODEL

Create a robust, extensible data model.

A celestial body should have structured properties such as:

## Identity
- unique ID
- display name
- object type
- tags
- parent object
- children
- metadata

## Transform
- position
- rotation
- scale/radius
- orientation
- local transform
- world transform

Rotation MUST remain supported. It is important for future terrain, atmosphere, clouds, textures, buildings, characters, and surface details.

## Physical properties
- mass
- density
- radius
- gravity
- velocity
- angular velocity
- spin
- temperature
- pressure
- collision properties
- material properties

## Orbital properties
- parent body
- orbital mode
- orbital radius
- orbital eccentricity
- inclination
- orbital speed
- orbital period
- orbital phase
- direction
- local orbital plane

The user must be able to specify an orbit around a selected object.

Examples:

- Planet A orbits Star S.
- Moon M orbits Planet A.
- A comet follows an elliptical orbit.
- The user can change orbital distance.
- The user can change orbital speed/period.
- The user can change orbital direction.

Do not force the player to manually position every frame.

The game should provide an understandable orbital setup tool.

---

# 6. PHYSICS AND SIMULATION MUST BE UNDERSTANDABLE

The current prototype moves objects strangely when Run is pressed.

Fix this.

The simulation must have an explicit model.

Provide simulation controls such as:

- paused
- play
- step
- simulation speed
- time scale
- reset simulation

The player must understand why an object moves.

Avoid arbitrary unexplained movement.

Gravity should be based on actual relationships and configurable parameters.

For orbital objects, provide a stable orbital representation rather than requiring the user to manually guess velocity vectors.

For advanced simulation, support both:

1. physically inspired behavior
2. configurable/fantasy rules

The game is not required to obey real-world physics everywhere.

---

# 7. PLANET CREATION MUST BECOME A REAL PLANET EDITOR

When the user creates a planet, it should not just be a blue sphere.

The player should be able to enter:

> Edit Planet

and move into a dedicated planet-level editing environment.

The planet editor can be:

- 3D
- 2D
- hybrid

Choose the architecture that gives the best combination of usability, performance, and future extensibility.

Inside the planet editor the player should eventually be able to create and edit:

- terrain
- mountains
- valleys
- plains
- cliffs
- caves
- oceans
- lakes
- rivers
- beaches
- rocks
- vegetation
- structures
- roads
- regions
- biomes
- weather systems
- settlements
- characters
- creatures

The first implementation does NOT need all of these at once.

But the architecture must make them possible.

---

# 8. TERRAIN SCULPTING

Implement a real terrain editing foundation.

At minimum:

- Raise
- Lower
- Smooth
- Flatten
- Flatten to target
- Erode or erosion-ready architecture
- Brush size
- Brush strength
- Falloff
- symmetry-ready architecture
- undo/redo

The user should be able to visibly see the terrain change.

Terrain data must be persistent.

Terrain changes must survive save/load.

Do not only modify a visual mesh without storing the underlying editable terrain representation.

---

# 9. SURFACE / MATERIAL SYSTEM

A planet should support a surface/material system.

The player should eventually be able to define:

- grass
- dirt
- rock
- sand
- snow
- ice
- water
- custom materials

Materials should be data-driven.

Do not hard-code every material into unrelated scripts.

Allow future user-created materials.

---

# 10. PLANET DETAIL LEVEL / ENTERING A WORLD

The player should be able to zoom into a planet.

Example flow:

Universe
-> select planet
-> Enter Planet
-> planet-scale editor
-> select region
-> zoom further
-> edit terrain/details
-> add objects
-> edit living systems

The player should feel like they are entering a deeper level of the universe.

Use hierarchical coordinate systems where appropriate.

Do not attempt to represent every kilometer of a planet with millions of unique nodes.

Use scalable representations and procedural/detail systems.

---

# 11. MANUAL GENERATION + PROCEDURAL GENERATION

The game must support both:

## Manual creation
Example:
- click Create Mountain
- sculpt it
- place it
- edit it

## Procedural generation

The user should eventually be able to define rules like:

> Place one rock every 10–15 meters.

or:

> Place a mountain every 150–250 kilometers.

or:

> Choose randomly from these five mountain templates.

or:

> Choose a random value between 10 and 20 and use that as the spacing.

This requires a data-driven procedural generation system.

Create a foundation for:

- generator nodes
- distributions
- random ranges
- weighted choices
- templates
- rules
- constraints
- seeds
- deterministic generation
- regenerate
- lock/freeze generated results

A seed must make procedural results reproducible.

---

# 12. GENERATION SHOULD NOT DESTROY USER WORK

Procedural generation needs clear modes:

- preview
- generate
- regenerate
- bake/apply
- undo

If the player manually modifies something after generation, regeneration should not silently destroy it.

Use stable IDs and ownership/source information where necessary.

---

# 13. CUSTOM OBJECTS

The player should eventually be able to create more than the built-in celestial types.

Architecture should support:

- object templates
- reusable object definitions
- components
- properties
- tags
- relationships
- behaviors

A future custom object could be:

- a tree
- a rock
- a building
- an alien
- a machine
- a vehicle
- a creature

---

# 14. BLENDER / EXTERNAL 3D ASSET IMPORT

Support importing external 3D assets.

The project should be designed so assets created in Blender can eventually be imported.

Examples:

- mountain model
- rock
- building
- character
- alien
- creature

Prefer standard Godot-supported asset formats/workflows.

Do not invent a fake importer.

Imported assets should be assignable to object templates.

The architecture should separate:

- asset
- object definition
- object instance

so one imported model can be reused many times.

---

# 15. INTERNAL MODELING TOOLS

The long-term goal is to reduce dependence on external tools.

Do NOT attempt to clone all of Blender immediately.

Instead, build an integrated modeling/tool system incrementally.

Long-term tools can include:

- primitive creation
- move
- rotate
- scale
- vertex editing
- face editing
- extrusion
- bevel
- subdivision
- sculpting
- material assignment
- object grouping

The internal system should be modular and can grow over time.

---

# 16. LIVING SYSTEMS / ECOLOGY

The player should eventually be able to create living systems.

Example:

- Plant A is food for Herbivore B.
- Herbivore B is hunted by Predator C.
- Predator C competes with Predator D.

The player should be able to define:

- species
- population
- diet
- predator/prey relationships
- reproduction
- lifespan
- movement
- habitat
- temperature tolerance
- resource needs
- energy
- behavior rules

This should become a graph/tree-like relationship editor.

Example:

Plant
  -> eaten by Herbivore
      -> hunted by Predator

Do not hard-code every species.

Use data-driven definitions.

---

# 17. CHARACTERS AND BEHAVIOR

Eventually the player should be able to place a character and define:

- movement
- goals
- needs
- behavior
- habitat
- food
- enemies
- allies
- jobs
- home
- navigation
- reproduction
- survival rules

A character should not simply be a static mesh.

However, implement this incrementally.

First create the architecture and a minimal working behavior system.

---

# 18. VISUAL RULE / BEHAVIOR EDITOR

Create a foundation for a visual logic system.

The user should eventually be able to create rules like:

IF temperature < X
AND water < Y
THEN plant growth decreases.

or:

IF creature sees predator
THEN flee.

or:

IF population > X
THEN food decreases.

Possible node categories:

- Event
- Condition
- Math
- Value
- Variable
- Object reference
- Relationship
- Action
- Random
- Timer

The exact UI can evolve.

Do not create a fake visual node editor that does nothing.

---

# 19. STAR SYSTEM

The existing star lighting is a GOOD feature.

Preserve and improve it.

A star should have:

- color
- intensity
- radius
- temperature-like parameter
- light range/behavior
- optional custom light settings

If the star changes from yellow to white, its light should visibly change accordingly.

Do not regress this functionality.

---

# 20. UI / INSPECTOR

The inspector is currently too shallow.

Create contextual inspectors.

When selecting a star, show star-related properties.

When selecting a planet, show planet-related properties.

When selecting a moon, show orbital properties.

When selecting terrain, show terrain tools.

When selecting a creature, show creature/ecology properties.

Do not show dozens of meaningless generic fields.

Group properties into sections:

- Identity
- Transform
- Physical
- Orbit
- Appearance
- Environment
- Terrain
- Generation
- Behavior
- Relationships
- Advanced

Use units and descriptions where useful.

---

# 21. TRANSFORM UX

Current transform editing is too awkward.

Provide clear direct manipulation:

- move
- rotate
- scale

Support:

- gizmos
- numeric fields
- snapping
- reset
- local/world transform modes

Rotation MUST remain available.

For orbiting bodies, provide dedicated orbit controls rather than expecting users to manually manipulate rotation/velocity.

---

# 22. THEMES / APPEARANCE SETTINGS

The current visual theme is acceptable and should be preserved as a default.

Add a proper Settings -> Appearance / Theme system.

The user should be able to:

- select a theme
- change UI appearance
- add/create themes
- edit theme properties
- preview a theme
- save the selected theme
- load it automatically next time

Theme data must be included in the user's save/settings system.

At minimum support:

- background
- panel
- text
- accent
- buttons
- selection
- borders
- editor viewport UI

The system should be data-driven so new themes can be added later without rewriting the UI.

---

# 23. SAVE / LOAD

The existing JSON idea is good. Keep it, but make it much more robust.

Save:

- universe metadata
- object IDs
- names
- object types
- transforms
- physical properties
- orbit relationships
- terrain data
- materials
- generation settings
- procedural seeds
- custom properties
- relationships
- rules
- theme/settings relevant to the project

Use a versioned schema.

Example:

{
  "schema_version": 2,
  ...
}

The save format must support migration in the future.

Do not silently lose data when loading older versions.

---

# 24. SAVE PRECISION

The current save data is not precise enough.

Use appropriate numeric precision and deterministic serialization.

Do not round coordinates unnecessarily.

Preserve enough precision for:

- universe-scale coordinates
- planet-scale coordinates
- local terrain coordinates
- orbital values
- velocities
- rotations

For very large worlds, use hierarchical/local coordinate systems rather than relying on one floating-point coordinate for everything.

---

# 25. UNIVERSE SCALE

The project must be designed around multiple scales:

1. Universe
2. Star system
3. Planet
4. Region
5. Local terrain
6. Object
7. Character-scale

The player should be able to zoom/enter between these levels.

Do not require one coordinate system to represent everything with perfect precision.

---

# 26. CAMERA

Provide understandable camera modes:

- orbit
- pan
- zoom
- focus selected
- frame selected
- enter object
- exit object
- optional free-fly

Camera behavior must be predictable.

Avoid unexplained automatic movement.

---

# 27. SIMULATION MODE VS CREATION MODE

The game can have modes such as:

- Create
- Edit
- Simulate
- Inspect

In Create/Edit mode the player can modify the universe.

In Simulate mode the universe runs.

Provide clear visual indication of the current mode.

Do not start simulation unexpectedly.

---

# 28. UNDO / REDO

Undo/redo must cover important editing actions.

At minimum:

- create object
- delete object
- move
- rotate
- scale
- terrain edits
- material edits
- generation
- property changes

Do not implement undo as a screenshot hack.

Use commands/actions where practical.

---

# 29. INPUT SYSTEM

Keep fully customizable input.

Every important action should have an action name such as:

- create_planet
- create_star
- select
- delete
- focus_selected
- enter_object
- exit_object
- play_simulation
- pause_simulation
- undo
- redo
- raise_terrain
- lower_terrain
- smooth_terrain

Allow:

- keyboard
- mouse
- controller later

Support multiple bindings and conflict detection.

Save bindings.

---

# 30. PERFORMANCE

The game is intended to grow very large.

Do not create one Node3D per microscopic detail.

Use:

- instancing
- procedural generation
- chunking
- level of detail
- spatial partitioning
- object pooling where useful
- batched rendering
- background generation where appropriate

Only introduce C++ GDExtension when profiling shows a real need.

Do not prematurely rewrite everything in C++.

---

# 31. ARCHITECTURE

Use modular systems.

Suggested structure:

universe_creator/
  project.godot
  README.md
  GAME_PROMPT.md
  scenes/
  scripts/
    app/
    universe/
    objects/
    editor/
    terrain/
    simulation/
    orbit/
    generation/
    ecology/
    rules/
    input/
    save/
    ui/
    assets/
    camera/
  native/
    include/
    src/
    gdextension/
  assets/
  shaders/
  tests/
  docs/
  tools/

Avoid giant scripts.

Use clear ownership.

Keep data models separate from presentation.

---

# 32. BUG-HUNTING REQUIREMENT

The project currently has many bugs.

Do not wait for the user to list every bug.

Perform a systematic audit.

Search for:

- parse errors
- type inference errors
- invalid API calls
- null references
- missing nodes
- broken scene paths
- invalid signals
- incorrect transforms
- incorrect delta usage
- physics instability
- accidental automatic movement
- save/load mismatches
- data loss
- UI values that do not affect actual state
- actions that appear to work but do nothing
- state that is not persisted
- broken undo/redo
- inconsistent object types
- bad resource paths
- incorrect assumptions about Godot 4.7.2

Fix classes of bugs, not only the first visible error.

---

# 33. DO NOT FAKE FEATURES

This is critical.

Never report a feature as implemented if it only exists visually.

If a button says:

"Generate"

then it must generate something.

If a property says:

"Gravity"

it must affect behavior.

If a setting says:

"Theme"

it must persist and apply.

If a save file contains terrain data, loading it must restore terrain.

If a relationship is shown in the UI, the simulation must understand it.

---

# 34. DEVELOPMENT STRATEGY

Do NOT attempt to finish every future feature in one giant implementation pass.

Instead:

## Phase 1 — Stabilize
- fix all Godot 4.7.2 errors
- make project run
- remove broken prototype behavior
- fix camera
- fix object creation
- fix inspector
- fix simulation controls
- fix save/load

## Phase 2 — Real universe editor
- proper celestial data model
- orbit system
- hierarchy
- direct manipulation
- planet entry
- terrain foundation
- materials
- undo/redo

## Phase 3 — Procedural world creation
- generator framework
- seeds
- templates
- rules
- manual + procedural generation

## Phase 4 — Living world
- objects
- characters
- plants
- animals
- ecology
- food webs
- behavior

## Phase 5 — Advanced tools
- custom rules
- visual scripting
- asset importing
- internal modeling tools
- advanced simulation

Always keep the project runnable.

---

# 35. TESTING

After changes:

1. Run static/structural tests.
2. Run Godot headless tests where possible.
3. Launch the project in Godot 4.7.2.
4. Test the actual UI.
5. Create a star.
6. Create a planet.
7. Create a moon.
8. Establish an orbit.
9. Enter a planet.
10. Edit terrain.
11. Change properties.
12. Run simulation.
13. Pause simulation.
14. Save.
15. Close/reload.
16. Load.
17. Verify state.
18. Test undo/redo.
19. Test theme changes.
20. Test procedural generation where implemented.

Do not claim success for tests that were not actually run.

---

# 36. DOCUMENTATION

Update:

- README.md
- docs/STATUS.md
- docs/ROADMAP.md
- architecture documentation when necessary

Clearly distinguish:

- implemented
- partially implemented
- planned
- unsupported

---

# 37. FINAL DELIVERY

At the end:

- provide the complete source project
- keep the project structure clean
- exclude unnecessary caches/build artifacts
- provide a ZIP if requested
- provide a runnable export only if actually generated and tested

Final report must include:

1. What was changed.
2. What bugs were fixed.
3. What systems were added.
4. What was actually tested.
5. What remains incomplete.
6. Exact launch instructions.
7. Any known limitations.

Never claim the game is finished when it is only a prototype.

The ultimate goal is a powerful but understandable universe-creation game.

> Don't play the universe. Create it.
