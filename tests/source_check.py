#!/usr/bin/env python3
"""Offline structural validation only. Does NOT compile or execute GDScript."""
from __future__ import annotations
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def require(condition: bool, description: str) -> None:
    if not condition:
        raise AssertionError(description)
    print('PASS:', description)


def gdscript_balance(source: str, path: Path) -> None:
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    in_string = None
    escape = False
    for line_number, line in enumerate(source.splitlines(), 1):
        if line.strip() and not line.startswith((' ', '#', '\t')) and not stack:
            assert line.startswith(('class_name ', 'extends ', 'const ', 'static ', 'var ', '@', 'func ', 'signal ', 'enum ')), f'{path.name}:{line_number} invalid top-level statement'
        for char in line:
            if in_string:
                if escape:
                    escape = False
                elif char == '\\':
                    escape = True
                elif char == in_string:
                    in_string = None
                continue
            if char == '#':
                break
            if char in ('"', "'"):
                in_string = char
            elif char in '([{':
                stack.append((char, line_number))
            elif char in ')]}':
                assert bool(stack) and stack[-1][0] == pairs[char], f'{path.name}:{line_number} delimiters mismatch'
                stack.pop()
    require(in_string is None and not stack, f'{path.name} delimiters and quoted strings complete')


def main():
    scripts = sorted((ROOT / 'scripts').rglob('*.gd'))
    require(len(scripts) >= 8, 'game is split into focused modules')
    classes = {}
    methods = {}
    for path in scripts:
        content = path.read_text(encoding='utf-8')
        class_match = re.search(r'^class_name\s+(\w+)', content, re.MULTILINE)
        require(class_match is not None, f'{path.name} declares a class')
        require(class_match.group(1) not in classes, f'{class_match.group(1)} has unique class_name')
        classes[class_match.group(1)] = path
        methods[path.stem] = set(re.findall(r'^func (\w+)\(', content, re.MULTILINE))
        for target in re.findall(r'preload\("res://([^"]+)"\)', content):
            require((ROOT / target).is_file(), f'{path.name} preload exists: {target}')
        gdscript_balance(content, path)
    scene = (ROOT / 'scenes/main/main.tscn').read_text()
    config = (ROOT / 'project.godot').read_text()
    require('run/main_scene="res://scenes/main/main.tscn"' in config, 'main scene registered')
    require('rendering_method="gl_compatibility"' in config, 'lightweight renderer specified')
    for resource in re.findall(r'path="res://([^"]+)"', scene):
        require((ROOT / resource).exists(), f'scene resource exists: {resource}')
    main = (ROOT / 'scripts/app/game.gd').read_text()
    ui = (ROOT / 'scripts/ui/editor_ui.gd').read_text()
    for used in sorted(set(re.findall(r'game\.(\w+)\(', ui))):
        require(used in methods['game'], f'UI calls implemented controller method: {used}')
    bindings = (ROOT / 'scripts/input/input_bindings.gd').read_text()
    used_actions = set(re.findall(r'bindings\.matches\(event, "(\w+)"\)', main))
    require(len(used_actions) >= 15, 'input actions are routed through shared bindings')
    for action in used_actions:
        require(f'"{action}"' in bindings, f'action {action} is defined')
    universe = (ROOT / 'scripts/universe/universe_store.gd').read_text()
    for key in ('version', 'objects', 'mass', 'radius', 'terrain', 'velocity', 'gravity', 'type'):
        require(f'"{key}"' in universe, f'project schema defines {key}')
    test = (ROOT / 'tests/workflow_test.gd').read_text()
    for step in ('create_body', 'sculpt', 'undo_edit', 'redo_edit', 'save_universe',
                 'load_universe', 'advance', 'set_binding', 'reset_defaults'):
        require(step in test, f'integration harness covers {step}')
    require((ROOT / 'README.md').is_file(), 'README present')
    require((ROOT / 'GAME_PROMPT.md').is_file(), 'original specification included')
    print(f'Offline structural validation passed for {len(scripts)} GDScript modules.')

if __name__ == '__main__':
    main()
