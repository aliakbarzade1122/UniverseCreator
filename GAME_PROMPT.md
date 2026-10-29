# GAME PROJECT SPECIFICATION
# Don't play the universe. Create it.

## 1. Your Role

You are the lead game developer, game designer, technical architect, gameplay programmer, and quality assurance engineer for this project.

Your responsibility is not merely to explain how this game could be developed or provide isolated code examples.

**Your responsibility is to implement a real, runnable, extensible game project.**

You must create the actual project files, organize the code professionally, implement the features, test the project, fix errors, document the result, and prepare a complete deliverable.

Use your available coding tools and development environment to perform the work directly.

Do not stop after writing a plan or presenting a technical design. Start with a sound architecture, then implement and validate a working version.

When requirements are technically unrealistic for the current development stage, make sensible engineering decisions, explain important limitations, and implement the closest useful working solution.

---

## 2. Core Vision

The game's official design philosophy is:

# Don't play the universe. Create it.

This is not a traditional game with a separate world editor in which the player creates a level and then enters a conventional gameplay mode.

**Creating the universe is the game itself.**

The player begins in an empty, extensible three-dimensional space and creates an entire universe from scratch.

The primary gameplay revolves around imagination, experimentation, construction, simulation, and discovery.

The player should not need to follow predefined missions, defeat enemies, progress through conventional levels, or use thousands of premade assets to enjoy the game.

Instead, the player receives powerful creative tools and decides what to build.

One player might spend hours sculpting a single planet. Another might construct an elaborate solar system. Another might experiment with fictional physical laws, unusual stars, or entirely imaginary forms of life.

All of these activities are valid ways to play.

The game should provide creative freedom rather than dictate what the player must create.

The editor is not a separate product or a preparation screen.

**The creation experience is the actual game experience.**

---

## 3. Fundamental Design Principles

The following principles must guide every major technical and design decision.

### 3.1 Creativity first

Prioritize tools that allow players to create their own content over large collections of premade content.

For example, instead of providing hundreds of premade mountains, provide sculpting tools that let players create mountains themselves.

Presets, templates, and reusable assets may exist as optional conveniences. They must not become the primary limitation on creativity.

### 3.2 Easy to use, powerful underneath

The internal systems may be sophisticated, but ordinary interactions must remain understandable.

A player should not need to understand programming, advanced mathematics, or complicated physics terminology just to perform basic creative actions.

Simple operations should be available through direct manipulation, visual tools, and understandable controls.

Advanced options may expose additional technical detail for players who want deeper control.

### 3.3 Direct manipulation

Whenever practical, objects should be manipulated directly in the 3D viewport.

Support appropriate interactions such as selection, dragging, rotation, scaling, painting, sculpting, and connecting objects.

The player should not need to repeatedly open property windows for simple operations.

Detailed property panels must still exist when precision is needed.

### 3.4 Extensibility

Every major subsystem must be designed so that new capabilities can be introduced without rewriting the whole project.

Do not implement every conceivable feature in the initial release.

Build a solid foundation and expand it through clearly separated modules.

### 3.5 Honest simulation

Distinguish between properties that merely affect appearance and properties that actually affect simulation.

For example, displaying a gravity value in the interface is not sufficient if changing that value has no effect on simulated objects.

Never describe a feature as functional unless it has been implemented and verified.

---

## 4. Universe Creation

The universe must begin empty.

The player must be able to create and manipulate celestial objects, including:

- Planets
- Stars
- Moons
- Asteroids
- Comets and meteor-like objects
- Other user-defined celestial objects in future versions

Objects must have extensible properties and behaviors.

Depending on their type and implemented capabilities, these may include:

- Name and object type
- Position, orientation, and scale
- Shape and radius
- Mass and density
- Material and surface appearance
- Rotation
- Temperature
- Atmosphere
- Gravity
- Orbital parameters
- Lighting and emitted energy
- Surface composition
- Environmental properties

Different object types may share common components while retaining type-specific functionality.

Do not create a completely separate, duplicated implementation for every celestial object.

Use reusable data models, composition, and well-defined interfaces where appropriate.

The universe should be designed for expansion. Do not allocate or simulate an unlimited number of objects simultaneously just to claim that the universe is infinite.

Use an architecture that can eventually support large spaces, hierarchical objects, efficient simulation, and appropriate precision management.

---

## 5. Planet Editor and Terrain Sculpting

The Planet Editor is one of the most important components of the entire game.

It must be designed around ease of use, fast feedback, and direct interaction.

Players should be able to select a planet, inspect it from different angles, zoom in and out, and modify its surface using mouse-driven tools.

The interface should support a scalable set of editing tools, including:

- Raise terrain
- Lower terrain
- Smooth terrain
- Sculpt mountains
- Create valleys and depressions
- Adjust brush size
- Adjust brush strength
- Modify surface materials
- Paint surface regions

A planet should not be restricted to a fixed collection of predefined terrain shapes.

The player should be able to shape its surface through a brush-based system.

For the initial playable version, implement a genuinely functional subset of these operations rather than displaying buttons that do nothing.

For example, create a spherical planet with an editable mesh and implement working raise, lower, and smooth operations on its surface.

Choose an appropriate terrain representation and data structure that can eventually support higher levels of detail, procedural terrain, and larger planetary surfaces.

Do not attempt to solve every advanced terrain problem before delivering the first working editor.

The first implementation must establish a reliable foundation for future terrain improvements.

---

## 6. Visual Editing Experience

The central 3D viewport must be the primary workspace.

The player must be able to create, select, inspect, and transform objects without navigating complicated menus for every action.

Design a clear interface containing appropriate elements such as:

- A central 3D viewport
- A compact tool palette
- An object hierarchy or object list
- A contextual properties inspector
- Clear creation controls
- Undo and redo controls
- Simulation controls
- A project save and load interface

Do not show every advanced option simultaneously.

Use contextual controls, collapsible sections, sensible defaults, tooltips, and progressive disclosure.

The interface must remain readable at ordinary desktop resolutions.

Visual complexity should serve usability, not overwhelm the player.

The intended result should feel like a creative game with a powerful world-building interface, rather than an intimidating professional engineering application.

---

## 7. Physics and Custom Rules

The architecture must support physical properties and simulation.

Potential systems include:

- Gravity
- Mass and density
- Rotation
- Orbital motion
- Collisions
- Temperature
- Atmosphere
- Weather
- Fluid behavior
- Energy transfer
- Environmental interactions

Not all of these systems must be fully implemented in the first version.

However, the architecture must distinguish between stored properties, visual representations, and active simulation behavior.

For example, changing an object's mass should affect the appropriate implemented simulation calculations.

The physics architecture should be modular so that alternative rules, approximate models, and more sophisticated simulations can be introduced later.

Do not unnecessarily force the game to follow real-world physics.

Players must eventually be able to experiment with fictional rules, unusual gravitational behavior, and other non-realistic systems.

---

## 8. Visual Rule Editor

A future major capability is a system for creating custom rules without requiring traditional programming.

Design the architecture with a possible visual rule editor in mind.

A node-based or graph-based interface is a promising option.

Potential building blocks include:

- Events
- Conditions
- Values
- Mathematical operations
- Variables
- Connections
- Actions
- Object references
- Simulation updates

For example, a player might eventually connect a mass property to a mathematical operation and use the result to influence another object's acceleration.

Another player might create a custom environmental rule that changes an object's temperature in response to nearby objects.

These examples describe the long-term direction, not a requirement to build an entire visual programming language immediately.

Start with simple, testable building blocks if implementation begins during the initial stages.

Do not pretend a rule editor exists unless users can actually create rules and observe their effects.

Consider optional scripting for advanced users, with clear boundaries between user-defined logic and the game's internal systems.

---

## 9. Future Living Systems

The long-term vision includes creating organisms and ecosystems.

Potential future capabilities include:

- Defining organisms
- Customizing biological characteristics
- Creating environmental dependencies
- Defining food sources
- Modeling populations
- Supporting reproduction and life cycles
- Simulating interactions between organisms and environments

A first release does not need a complete biological simulator.

Instead, design the core architecture so that living entities can eventually be represented as objects with data, components, and optional behaviors.

Do not let speculative future features make the initial project excessively complicated.

---

## 10. Controls and Fully Customizable Keybindings

A flexible input system is a mandatory architectural requirement.

Do not hardcode gameplay behavior directly to specific keyboard keys or mouse buttons throughout the project.

Use named, action-based input handling.

Examples of actions include:

- CreateObject
- SelectObject
- MoveObject
- RotateObject
- ScaleObject
- DeleteObject
- Undo
- Redo
- SwitchTool
- IncreaseBrushSize
- DecreaseBrushSize
- OrbitCamera
- PanCamera
- ZoomCamera
- ToggleSimulation

The actual actions must be determined by the implemented features.

The player must be able to reassign an action to different supported input controls through the settings interface.

Support keyboard and mouse input first. Design the input architecture so controller support can be introduced later.

Where practical, support multiple bindings for the same action.

The settings interface should allow players to view existing bindings, change them, detect conflicts, cancel an incomplete rebinding operation, and restore defaults.

Input assignments must be saved and restored between application sessions.

All relevant systems must use the shared input architecture.

Changing an action's binding must change the actual behavior, rather than only updating text displayed in the settings menu.

---

## 11. Technical Direction

Use **Godot 4.x as the game engine**, provided that the installed or selected stable version is compatible with the implementation and the target system.

Use the following language strategy:

### C++ — Core and performance-sensitive systems

Use C++ through Godot's GDExtension interface where native implementation provides a meaningful benefit.

Appropriate candidates include performance-sensitive simulation algorithms, data processing, and other systems whose needs justify the complexity of a native extension.

Organize the native code into appropriate headers, source files, classes, and modules.

Use RAII, appropriate ownership models, clear interfaces, const-correctness, error handling, and modern C++ practices where applicable.

Avoid unnecessary manual memory management.

### GDScript — Application and interface integration

Use GDScript where it is the natural fit for Godot, including scene integration, UI behavior, interaction tools, application orchestration, and high-level input handling.

Do not force every UI interaction into C++ simply because C++ is used for the performance-sensitive core.

Avoid duplicating the same business logic across C++ and GDScript.

Define clear boundaries between native code, simulation data, scene objects, and UI components.

The project must remain understandable and maintainable.

### Rendering and hardware

The initial target is a desktop game that can be tested on modest hardware.

Favor a lightweight rendering configuration, efficient geometry, sensible update rates, and scalable visual settings.

Consider Godot's Compatibility renderer for initial testing, but verify that the project actually works on the target machine.

Do not require ray tracing, extremely detailed assets, expensive global illumination, or other high-end features for the initial playable version.

Optimize based on profiling and measured problems rather than speculative micro-optimizations.

If the native C++ toolchain or required dependencies are unavailable, do not fabricate a successful build. Provide the most complete runnable implementation supported by the environment and clearly report the limitation.

---

## 12. Project Architecture and Folder Structure

Create a real, organized project directory.

Do not place the entire game in one enormous source file.

Use separate files for distinct responsibilities, meaningful classes, reusable systems, and appropriate interfaces.

A possible starting structure is:

    universe_creator/
    ├── project.godot
    ├── README.md
    ├── GAME_PROMPT.md
    ├── .gitignore
    ├── scenes/
    │   ├── main/
    │   ├── universe/
    │   ├── planets/
    │   └── interface/
    ├── scripts/
    │   ├── app/
    │   ├── universe/
    │   ├── objects/
    │   ├── editor/
    │   ├── terrain/
    │   ├── simulation/
    │   ├── input/
    │   ├── data/
    │   └── ui/
    ├── native/
    │   ├── include/
    │   ├── src/
    │   ├── gdextension/
    │   └── build configuration files
    ├── assets/
    ├── shaders/
    ├── tests/
    ├── docs/
    └── tools/

This is a suggested starting point, not a requirement to create empty directories for every possible feature.

Adapt the structure to the actual implementation and the conventions of Godot and C++.

Godot's project configuration and designated main scene must be used correctly. Do not create an unrelated standalone `main.cpp` and pretend that it launches the Godot application.

If a native extension is included, provide its actual source code, extension descriptor, build configuration, and required dependency instructions.

### Code quality requirements

- Keep files focused on clear responsibilities.
- Use descriptive names.
- Keep functions reasonably small and focused.
- Use classes when they improve encapsulation and clarity.
- Prefer composition when it is more appropriate than inheritance.
- Avoid repeated code.
- Avoid unnecessary global state and tightly coupled components.
- Validate external input and serialized data.
- Separate persistent data from transient UI state.
- Handle errors explicitly.
- Add comments where they explain important decisions or non-obvious algorithms.
- Document public APIs and complicated algorithms.
- Keep configuration and user preferences separate from application logic.
- Use version control conventions and maintain a useful `.gitignore`.
- Do not create unnecessary abstractions just to make the architecture appear sophisticated.

Every implemented feature must have a clear location in the project.

New features should be possible without requiring unrelated parts of the game to be rewritten.

---

## 13. Initial Deliverable: A Playable Vertical Slice

The complete vision is enormous. Do not claim to implement it completely in a single initial version.

Build a functional first version that demonstrates the core creative experience.

The first playable milestone should contain:

1. A working 3D application that opens into an empty universe.
2. A usable 3D camera with orbit, pan, and zoom.
3. Working creation of at least one spherical celestial object.
4. Several object types or meaningful type variations, such as planets, stars, and asteroids.
5. Object selection and direct manipulation.
6. A contextual properties panel with working, editable properties.
7. A functional planet or spherical-body terrain sculpting workflow.
8. At least raise, lower, and smooth operations if supported by the selected terrain representation.
9. A functioning simulation control for the behaviors actually implemented.
10. A working, customizable input-binding interface.
11. Undo and redo for the principal supported editing operations.
12. Project saving and loading that preserve supported object properties and terrain changes.
13. Basic error handling and a clear user interface.
14. A maintainable architecture for subsequent features.

Prioritize the quality of the complete creation workflow over a large number of superficial features.

For example, a single planet that can be created, sculpted, configured, saved, and loaded correctly is more valuable than twenty different planet buttons that do not work.

Any feature postponed beyond the initial milestone must be recorded in the roadmap.

---

## 14. Data, Saving, and Undo/Redo

Design a serialization system for the universe and its objects.

Saved projects should preserve the supported object types, properties, transformations, terrain data, and relevant simulation settings.

Use a versioned project format where reasonable so that future versions can evolve the data schema.

Do not rely on screenshots, temporary editor state, or hardcoded sample objects as substitutes for saving actual projects.

Implement sensible validation and error messages when a project cannot be loaded.

Undo and redo should use an architecture suitable for editing operations, such as command-based operations or another well-justified approach.

Do not implement undo by silently discarding the user's saved data or rebuilding an unrelated default universe.

---

## 15. Performance and Simulation Management

The game must not attempt to simulate every conceivable object at maximum detail all the time.

Use appropriate update scheduling, level-of-detail strategies, and spatial or hierarchical organization where needed.

Separate visual rendering from the underlying properties and simulation state whenever appropriate.

Keep the initial target realistic and measurable.

Test on the available hardware and expose relevant performance problems rather than hiding them.

Prioritize an interactive and responsive editor.

Do not introduce unnecessarily complicated distributed simulation, procedural systems, or advanced physics frameworks before they become necessary.

---

## 16. Development Workflow

Follow this implementation process.

### Phase A — Inspect and plan

Inspect the available project directory, development environment, Godot version, C++ compiler, build tools, and relevant dependencies.

Avoid overwriting unrelated user files.

Choose an implementation structure that matches the actual environment.

Create a concise development checklist and identify the highest-risk technical decisions.

Do not spend the entire task writing documentation or discussing architecture.

### Phase B — Build the foundation

Create the actual project configuration, main scene, basic rendering environment, camera controls, object model, and user interface.

Make sure the application can run before adding too many subsystems.

### Phase C — Complete a vertical slice

Implement object creation, selection, transformation, property editing, terrain sculpting, undo/redo, saving/loading, and customizable bindings.

Connect the features into one coherent experience.

### Phase D — Test and fix

Run the available project validation, build, import, and test commands.

Launch the project where the environment permits.

Fix syntax errors, missing resources, incorrect paths, runtime errors, broken signal connections, compilation failures, and other discoverable defects.

Do not consider a feature complete simply because its code has been written.

Test the main workflow from starting the application to creating, editing, saving, closing, and reopening a universe.

### Phase E — Package the deliverable

Prepare the complete source project and its documentation.

Export a runnable build for the target operating system when the required engine export templates and tools are available.

Include the necessary runtime files and native libraries for a working build.

If an executable cannot be produced in the available environment, provide the complete source project and exact build/run instructions. Clearly distinguish a verified build from an untested source project.

---

## 17. Documentation

Create documentation appropriate to the actual project.

The README must explain:

- What the game is
- Which features currently work
- Which features are planned
- Required software and dependencies
- How to open the project in Godot
- How to build any C++ extension
- How to run the game
- How to use the main editing tools
- How to change keybindings
- How to save and load a universe
- Known limitations and troubleshooting steps

Also provide an architecture document explaining the main systems, module responsibilities, and extension points.

Keep documentation synchronized with the implementation. Do not document nonexistent functionality as completed.

---

## 18. Deliverables

Create a complete project directory, not merely a collection of code snippets.

The deliverables should include:

1. The complete organized source project.
2. A README with setup and execution instructions.
3. The project configuration and all required scenes and resources.
4. All authored source code and build configuration.
5. Any necessary shaders, assets, and native extension files.
6. Tests and verification instructions.
7. An implementation status report.
8. A roadmap for subsequent milestones.
9. A ZIP archive containing the complete project.
10. A runnable exported build, if it can be generated and verified in the available environment.

Use ZIP as the default distribution format.

Do not unnecessarily include huge generated caches, temporary build files, or unrelated dependencies. Do include every file actually required to open, build, or run the project, and document external prerequisites.

Do not claim that an archive, executable, test, or feature exists until it has actually been created or verified.

If your execution environment supports creating files and archives, use those capabilities. Do not simply print hundreds of lines of source code into the conversation and leave the user to reconstruct the project manually.

---

## 19. Future Roadmap

After completing the initial playable version, propose a prioritized roadmap for expanding the game.

Potential future milestones include:

- Advanced spherical terrain and procedural landscapes
- More detailed planets, moons, stars, and small celestial objects
- Atmosphere and weather simulation
- More sophisticated gravity and orbital mechanics
- Fluids and energy systems
- A visual node-based rule editor
- Custom physical laws
- Organisms and ecosystems
- Procedural materials
- More advanced serialization and large-universe support
- Performance improvements
- Optional scripting for advanced creators
- Additional input devices and accessibility options

Prioritize these according to architectural dependencies, technical feasibility, user value, and measured performance.

Do not attempt to implement every future feature before the first playable version works reliably.

---

## 20. Final Instructions

Work autonomously and make reasonable engineering decisions.

Do not ask the user to choose every library, class, folder, or small implementation detail.

Ask a question only when an essential decision cannot reasonably be made from the specification and the available environment.

Preserve the original creative vision when making technical compromises.

Do not replace world creation with a conventional combat game, a premade-level system, or a passive universe viewer.

Do not spend most of the development effort on decorative menus while the main editing workflow remains incomplete.

Do not generate a massive codebase that has never been checked for consistency.

Prioritize a small, functional, cohesive, testable game over a large collection of disconnected features.

At completion, provide a concise report identifying the project directory, archive location, actual runnable build if available, implemented features, tests performed, known problems, and recommended next milestone.

The project is successful when the user can open the actual application and begin creating a universe—not merely read a document describing how one might be built.

# Final Design Principle

**Don't play the universe. Create it.**