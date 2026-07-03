class_name PathfindingService
extends Node
## Wraps AStarGrid2D over the WorldGrid road network. Only road cells are
## walkable; no diagonals; equal cost per cell. Lazily rebuilds after
## roads_changed so bulk edits cost one rebuild.

@export var world_grid: WorldGrid

var _astar := AStarGrid2D.new()
var _dirty := true


func _ready() -> void:
	_astar.region = Rect2i(0, 0, world_grid.grid_width, world_grid.grid_height)
	_astar.cell_size = Vector2.ONE
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_astar.update()
	EventBus.roads_changed.connect(func() -> void: _dirty = true)


## Road-cell path from one cell to another, both inclusive. Empty array
## when either endpoint is not a road or no connection exists.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if _dirty:
		_rebuild()
	if not world_grid.is_in_bounds(from) or not world_grid.is_in_bounds(to):
		return []
	if _astar.is_point_solid(from) or _astar.is_point_solid(to):
		return []
	return _astar.get_id_path(from, to)


func _rebuild() -> void:
	_astar.fill_solid_region(_astar.region, true)
	for cell in world_grid.get_road_cells():
		_astar.set_point_solid(cell, false)
	_dirty = false
