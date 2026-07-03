extends Node
## Global signal hub for decoupled communication between systems.
## Systems emit and connect here instead of referencing each other directly.
## Signals are added incrementally as each MVP step needs them.

## Emitted by WorldGrid when the cell under the mouse changes.
## Carries WorldGrid.INVALID_CELL when the pointer leaves the grid.
signal cell_hovered(cell: Vector2i)

## Emitted by BuildController whenever road cells are added or removed (Step 3).
signal roads_changed

## Emitted by BuildController when the active build tool changes (Step 3).
signal build_mode_changed(mode: StringName)
