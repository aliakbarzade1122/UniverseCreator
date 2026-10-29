Read these files completely before changing the project:

1. `GAME_PROMPT.md` (the main specification)
2. `README.md`
3. `docs/STATUS.md`
4. `docs/ROADMAP.md`
5. `project.godot`
6. all relevant scenes under `scenes/`
7. all scripts under `scripts/`
8. all tests under `tests/`

Then inspect the actual project currently in the workspace.

Follow `GAME_PROMPT.md` as the authoritative specification.

IMPORTANT:
- The current project contains many bugs and architectural weaknesses.
- Do NOT wait for the user to report every bug.
- Perform a systematic audit of the whole project.
- Fix existing bugs before adding large new systems.
- Target Godot 4.7.2 Stable.
- Do not use the .NET build.
- Do not merely give advice or code snippets.
- Modify the actual project files.
- Do not fake features with UI-only placeholders.
- Every exposed property must either work or be clearly marked as unsupported/planned.
- Preserve good existing features, especially the star lighting/color behavior.
- Do not remove rotation just because a sphere has no visible directional detail yet; rotation will matter for future terrain, atmosphere, materials, buildings, and surface detail.

PRIORITY ORDER:

1. Make the project cleanly run in Godot 4.7.2.
2. Fix parse/type/API/runtime errors across the project, not only the first error.
3. Stop unexplained automatic movement when simulation starts.
4. Make simulation state explicit: paused/play/step/speed.
5. Replace the simplistic sphere-only celestial object implementation with a robust data-driven celestial-body model.
6. Implement meaningful planet properties.
7. Implement proper parent/child relationships and orbital controls:
   - planet around star
   - moon around planet
   - configurable distance, speed/period, direction, inclination, phase
8. Improve camera and direct manipulation.
9. Improve the contextual inspector.
10. Add a real planet-entry/editor architecture.
11. Build the foundation for real terrain editing and persistent terrain data.
12. Add manual + procedural generation architecture with seeds and reproducible results.
13. Improve save/load precision and schema versioning.
14. Add project theme/appearance settings and persist them in settings/save data.
15. Preserve undo/redo and make it cover real editing operations.

LONG-TERM FEATURES FROM THE SPECIFICATION:
- terrain sculpting
- mountains, valleys, rocks, water, biomes
- procedural generation rules
- reusable templates
- Blender/external 3D asset import
- internal modeling tools
- characters and creatures
- plant/animal systems
- predator/prey and food-chain relationships
- behavior rules
- visual rule editor
- multi-scale universe/planet/local editing

Do NOT try to pretend all long-term features are already finished. Build them incrementally and leave clean architecture for the next phases.

TESTING REQUIREMENTS:

After implementation:
- run available static tests
- run Godot headless tests where possible
- launch the actual project in Godot 4.7.2
- create at least a star, planet, and moon
- test an orbit
- test simulation pause/play
- test planet entry if implemented
- test terrain editing if implemented
- save and reload a test universe
- verify data actually persists
- test undo/redo
- test theme persistence

If something cannot be tested because the environment lacks a required dependency, say so explicitly.

Before finishing, update:
- `docs/STATUS.md`
- `docs/ROADMAP.md`
- `README.md` if launch instructions changed

Final response must report:
- exact files/systems changed
- exact tests actually run
- exact known failures
- exact incomplete features
- how to launch the current build

Do not claim anything was verified unless you actually verified it.
