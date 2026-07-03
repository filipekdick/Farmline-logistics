extends Label
## Minimal debug readout. Each system appends its state here as the MVP
## steps land; for now: FPS, hovered cell, active tool and road count.

@export var world_grid: WorldGrid

var _hovered_cell: Vector2i = WorldGrid.INVALID_CELL
var _mode: StringName = &"select"


func _ready() -> void:
	EventBus.cell_hovered.connect(_on_cell_hovered)
	EventBus.build_mode_changed.connect(_on_build_mode_changed)


func _process(_delta: float) -> void:
	var cell_text := "-"
	if _hovered_cell != WorldGrid.INVALID_CELL:
		cell_text = "(%d, %d)" % [_hovered_cell.x, _hovered_cell.y]
	var lines: Array[String] = [
		"FPS: %d" % Engine.get_frames_per_second(),
		"Cell: %s" % cell_text,
		"Tool: %s   [R]oad [X] demolish [Esc] select" % _mode,
		"Roads: %d" % world_grid.get_road_cells().size(),
	]
	text = "\n".join(lines)


func _on_cell_hovered(cell: Vector2i) -> void:
	_hovered_cell = cell


func _on_build_mode_changed(mode: StringName) -> void:
	_mode = mode
