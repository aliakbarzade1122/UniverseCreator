#!/usr/bin/env python3
"""Independent offline source audit (NOT a GDScript compile/runtime test)."""
from __future__ import annotations
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]

def check(condition: bool, label: str):
    assert condition, label
    print('PASS:', label)

scripts = {p.stem: p.read_text(encoding='utf-8') for p in (ROOT / 'scripts').rglob('*.gd')}
project = (ROOT / 'project.godot').read_text()
check('gl_compatibility' in project, 'compatibility renderer configured')
check(len(scripts) >= 11, 'data/view/orbit/simulation/appearance modules exist')
check('var gravity_scale := 0.0' in scripts['game'], 'free-body gravity defaults to OFF')
check('var running := false' in scripts['game'], 'simulation defaults to paused')
check('func step_simulation()' in scripts['game'] and 'func reset_simulation()' in scripts['game'], 'simulation step/reset routes exist')
check('Orbits.apply(bodies, delta)' in scripts['game'], 'orbit solver connected to simulation')
check('"schema_version": VERSION' in scripts['universe_store'], 'versioned schema v2 used')
check('schema != 1 and schema != VERSION' in scripts['universe_store'], 'legacy v1 validation/migration path exists')
check('Orbital parent cycle detected' in scripts['universe_store'], 'cycle validation source present')
check('not force' in scripts['celestial_body'] and 'terrain_dirty' in scripts['celestial_body'], 'regeneration has manual-work guard')
check('random.seed = seed' in scripts['celestial_body'], 'generator uses explicit seed')
check('func enter_planet()' in scripts['game'] and 'func exit_planet()' in scripts['game'], 'planet focused editing context exists')
check('AppearanceSettings' in scripts['game'] and 'func apply_palette(' in scripts['editor_ui'], 'theme palette connected to visible UI')
check('theme_palette' in scripts['universe_store'], 'project palette serialized')
check('light.light_color' in scripts['celestial_body'], 'star color updates actual light')
check('light.light_energy' in scripts['celestial_body'], 'star intensity updates actual light')
check('func edit_orbit' in scripts['game'] and 'func edit_atmosphere' in scripts['game'], 'inspector mutators exist')
check('func generate_selected' in scripts['game'], 'generation mutator exists')
check('func _valid_orbit' in scripts['universe_store'], 'orbit typed/ranged validation exists')
check('func load_universe' in scripts['game'] and 'history.clear()' in scripts['game'], 'load clears edit history')
check('"Flatten"' in scripts['celestial_body'] and '"Flatten"' in scripts['editor_ui'], 'flatten tool implementation and UI wired')
for filename in ('workflow_test.gd', 'v2_workflow_test.gd'):
    check((ROOT / 'tests' / filename).exists(), filename + ' present (requires Godot)')
# Verify declared classes don't reference missing dependencies under preload or scene paths.
for path in (ROOT / 'scripts').rglob('*.gd'):
    for rel in re.findall(r'(?:preload|load)\("res://([^"\n]+)"\)', path.read_text()):
        check((ROOT / rel).is_file(), f'{path.name} resource resolves: {rel}')
print('Offline v2 audit finished: source checks only; runtime not verified.')
