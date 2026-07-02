extends Label
## Minimal debug readout. Each system appends its state here as the MVP
## steps land; for now: FPS and the hovered grid cell.

var _hovered_cell: Vector2i = WorldGrid.INVALID_CELL


func _ready() -> void:
	EventBus.cell_hovered.connect(_on_cell_hovered)


func _process(_delta: float) -> void:
	var cell_text := "-"
	if _hovered_cell != WorldGrid.INVALID_CELL:
		cell_text = "(%d, %d)" % [_hovered_cell.x, _hovered_cell.y]
	text = "FPS: %d\nCelula: %s" % [Engine.get_frames_per_second(), cell_text]


func _on_cell_hovered(cell: Vector2i) -> void:
	_hovered_cell = cell
