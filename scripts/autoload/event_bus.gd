extends Node
## Global signal hub for decoupled communication between systems.
## Systems emit and connect here instead of referencing each other directly.
## Signals are added incrementally as each MVP step needs them.

## Emitted by WorldGrid when the cell under the mouse changes.
## Carries WorldGrid.INVALID_CELL when the pointer leaves the grid.
signal cell_hovered(cell: Vector2i)
