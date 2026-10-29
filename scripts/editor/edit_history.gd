class_name EditHistory
extends RefCounted
## Snapshot-based editing transactions. A whole brush stroke is one undo command.

const MAX_ENTRIES := 24
var undo_stack: Array = []
var redo_stack: Array = []

func commit(before: Dictionary, after: Dictionary, label: String) -> void:
    if before == after:
        return
    undo_stack.append({"before": before.duplicate(true), "after": after.duplicate(true), "label": label})
    if undo_stack.size() > MAX_ENTRIES:
        undo_stack.pop_front()
    redo_stack.clear()

func undo() -> Dictionary:
    if undo_stack.is_empty():
        return {}
    var entry: Dictionary = undo_stack.pop_back()
    redo_stack.append(entry)
    return entry["before"].duplicate(true)

func redo() -> Dictionary:
    if redo_stack.is_empty():
        return {}
    var entry: Dictionary = redo_stack.pop_back()
    undo_stack.append(entry)
    return entry["after"].duplicate(true)

func clear() -> void:
    undo_stack.clear()
    redo_stack.clear()
