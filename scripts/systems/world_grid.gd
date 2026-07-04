class_name WorldGrid
extends Node
## Authoritative logical grid. Owns all WorldCell state and the only
## world<->cell coordinate conversion in the project. Also tracks which
## cell is under the mouse (via math intersection with the y=0 plane),
## moves the hover highlight, and broadcasts EventBus.cell_hovered.

const INVALID_CELL := Vector2i(-1, -1)

@export var grid_width: int = 64
@export var grid_height: int = 64
@export var cell_size: float = 2.0
## Translucent quad moved over the hovered cell.
@export var hover_highlight: Node3D

var hovered_cell: Vector2i = INVALID_CELL

var _cells: Array[WorldCell] = []
var _ground_plane := Plane(Vector3.UP, 0.0)


func _ready() -> void:
	_cells.resize(grid_width * grid_height)
	for i in _cells.size():
		_cells[i] = WorldCell.new()
	if hover_highlight:
		hover_highlight.scale = Vector3(cell_size / 2.0, 1.0, cell_size / 2.0)


func _process(_delta: float) -> void:
	_update_hover()


func get_cell(cell: Vector2i) -> WorldCell:
	if not is_in_bounds(cell):
		return null
	return _cells[cell.y * grid_width + cell.x]


func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < grid_width and cell.y >= 0 and cell.y < grid_height


func world_to_cell(world_pos: Vector3) -> Vector2i:
	return Vector2i(floori(world_pos.x / cell_size), floori(world_pos.z / cell_size))


## True when any of the cells has an orthogonally adjacent road cell.
## Used by placement rules for buildings and fields.
func any_adjacent_road(cells: Array[Vector2i]) -> bool:
	return adjacent_road_cell(cells) != INVALID_CELL


## First road cell orthogonally adjacent to any of the given cells, or
## INVALID_CELL. This is the road access point vehicles drive to.
func adjacent_road_cell(cells: Array[Vector2i]) -> Vector2i:
	for cell in cells:
		for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var neighbor_cell: Vector2i = cell + offset
			var neighbor := get_cell(neighbor_cell)
			if neighbor != null and neighbor.is_road:
				return neighbor_cell
	return INVALID_CELL


func get_road_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for i in _cells.size():
		if _cells[i].is_road:
			result.append(Vector2i(i % grid_width, i / grid_width))
	return result


func cell_to_world_center(cell: Vector2i) -> Vector3:
	return Vector3(
		(cell.x + 0.5) * cell_size,
		0.0,
		(cell.y + 0.5) * cell_size)


## Cell currently under the given screen position, or INVALID_CELL when the
## pointer misses the ground plane or falls outside the grid.
func screen_to_cell(screen_pos: Vector2) -> Vector2i:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return INVALID_CELL
	var hit = _ground_plane.intersects_ray(
		camera.project_ray_origin(screen_pos), camera.project_ray_normal(screen_pos))
	if hit == null:
		return INVALID_CELL
	var cell := world_to_cell(hit)
	return cell if is_in_bounds(cell) else INVALID_CELL


func _update_hover() -> void:
	var cell := screen_to_cell(get_viewport().get_mouse_position())
	if cell == hovered_cell:
		return
	hovered_cell = cell
	if hover_highlight:
		hover_highlight.visible = hovered_cell != INVALID_CELL
		if hovered_cell != INVALID_CELL:
			hover_highlight.global_position = (
				cell_to_world_center(hovered_cell) + Vector3(0.0, 0.02, 0.0))
	EventBus.cell_hovered.emit(hovered_cell)
