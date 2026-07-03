class_name BuildController
extends Node
## Player build input. Owns the active tool mode and applies edits to the
## authoritative WorldGrid; visuals react through EventBus signals.
## Step 3 scope: road tool (click-drag) and demolish tool for roads.

const MODE_SELECT := &"select"
const MODE_ROAD := &"road"
const MODE_DEMOLISH := &"demolish"

@export var world_grid: WorldGrid

var mode: StringName = MODE_SELECT

var _dragging := false
var _last_drag_cell: Vector2i = WorldGrid.INVALID_CELL


func _ready() -> void:
	EventBus.build_mode_changed.emit(mode)


func set_mode(new_mode: StringName) -> void:
	if mode == new_mode:
		return
	mode = new_mode
	_dragging = false
	EventBus.build_mode_changed.emit(mode)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				set_mode(MODE_ROAD)
			KEY_X:
				set_mode(MODE_DEMOLISH)
			KEY_ESCAPE:
				set_mode(MODE_SELECT)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_last_drag_cell = WorldGrid.INVALID_CELL
			_apply_tool_at(world_grid.screen_to_cell(event.position))
		else:
			_dragging = false
			_last_drag_cell = WorldGrid.INVALID_CELL
	elif event is InputEventMouseMotion and _dragging:
		_apply_tool_at(world_grid.screen_to_cell(event.position))


func _apply_tool_at(cell: Vector2i) -> void:
	if cell == WorldGrid.INVALID_CELL:
		return
	# Fill the gap when the mouse moves faster than one cell per frame.
	var cells := _segment_cells(_last_drag_cell, cell)
	_last_drag_cell = cell
	var changed := false
	for c in cells:
		match mode:
			MODE_ROAD:
				changed = _place_road(c) or changed
			MODE_DEMOLISH:
				changed = _demolish(c) or changed
	if changed:
		EventBus.roads_changed.emit()


func _place_road(cell: Vector2i) -> bool:
	var data := world_grid.get_cell(cell)
	if data == null or data.is_road or not data.is_buildable:
		return false
	data.is_road = true
	data.road_id = &"dirt"
	data.is_buildable = false
	return true


func _demolish(cell: Vector2i) -> bool:
	var data := world_grid.get_cell(cell)
	if data == null or not data.is_road:
		return false
	data.is_road = false
	data.road_id = &""
	data.is_buildable = true
	return true


## All cells on the straight segment from a to b, inclusive of b.
## When a is invalid (drag start) only b is returned.
func _segment_cells(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if a == WorldGrid.INVALID_CELL or a == b:
		result.append(b)
		return result
	var steps: int = maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		result.append(Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t))))
	return result
