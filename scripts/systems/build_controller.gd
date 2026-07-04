class_name BuildController
extends Node
## Player build input. Owns the active tool mode and applies edits to the
## authoritative WorldGrid; visuals react through EventBus signals.
## Tools: select, road (click-drag), building placement, demolish.

const MODE_SELECT := &"select"
const MODE_ROAD := &"road"
const MODE_FIELD := &"field"
const MODE_BUILDING := &"building"
const MODE_DEMOLISH := &"demolish"

@export var world_grid: WorldGrid
@export var building_manager: BuildingManager
@export var field_manager: FieldManager
@export var pathfinding_service: PathfindingService
@export var vehicle_manager: VehicleManager
@export var economy_manager: EconomyManager

var mode: StringName = MODE_SELECT
## Which building the building tool places (a BuildingDef id).
var building_def_id: StringName = &""

var _dragging := false
var _last_drag_cell: Vector2i = WorldGrid.INVALID_CELL
## First corner of the field rectangle being dragged.
var _field_anchor: Vector2i = WorldGrid.INVALID_CELL
## Previously selected building, for the Step 7 debug route.
var _prev_building_id: int = -1


func _ready() -> void:
	# Deferred so UI nodes (readied later) catch the initial mode.
	EventBus.build_mode_changed.emit.call_deferred(mode, building_def_id)


func set_mode(new_mode: StringName, def_id: StringName = &"") -> void:
	if mode == new_mode and building_def_id == def_id:
		return
	mode = new_mode
	building_def_id = def_id
	_dragging = false
	_field_anchor = WorldGrid.INVALID_CELL
	EventBus.build_mode_changed.emit(mode, building_def_id)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				set_mode(MODE_ROAD)
			KEY_F:
				set_mode(MODE_FIELD)
			KEY_X:
				set_mode(MODE_DEMOLISH)
			KEY_ESCAPE:
				set_mode(MODE_SELECT)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_on_press(world_grid.screen_to_cell(event.position))
		else:
			if mode == MODE_FIELD:
				_finish_field(world_grid.screen_to_cell(event.position))
			_dragging = false
			_last_drag_cell = WorldGrid.INVALID_CELL
	elif event is InputEventMouseMotion and _dragging:
		_apply_drag_tool_at(world_grid.screen_to_cell(event.position))


func _on_press(cell: Vector2i) -> void:
	if cell == WorldGrid.INVALID_CELL:
		return
	match mode:
		MODE_SELECT:
			_select_at(cell)
		MODE_BUILDING:
			building_manager.place_building(building_def_id, cell)
		MODE_FIELD:
			_field_anchor = cell
		MODE_ROAD, MODE_DEMOLISH:
			_dragging = true
			_last_drag_cell = WorldGrid.INVALID_CELL
			_apply_drag_tool_at(cell)


func _finish_field(release_cell: Vector2i) -> void:
	if _field_anchor == WorldGrid.INVALID_CELL:
		return
	var end := release_cell if release_cell != WorldGrid.INVALID_CELL else _field_anchor
	var top_left := Vector2i(mini(_field_anchor.x, end.x), mini(_field_anchor.y, end.y))
	var bottom_right := Vector2i(maxi(_field_anchor.x, end.x), maxi(_field_anchor.y, end.y))
	_field_anchor = WorldGrid.INVALID_CELL
	field_manager.create_field(Rect2i(top_left, bottom_right - top_left + Vector2i.ONE))


func _select_at(cell: Vector2i) -> void:
	var vehicle := vehicle_manager.vehicle_at(cell)
	if vehicle != null:
		_prev_building_id = -1
		EventBus.entity_selected.emit(&"vehicle", vehicle.id)
		return
	var building := building_manager.building_at(cell)
	if building != null:
		if _prev_building_id >= 0 and _prev_building_id != building.id:
			_show_debug_route(_prev_building_id, building.id)
		_prev_building_id = building.id
		EventBus.entity_selected.emit(&"building", building.id)
		return
	_prev_building_id = -1
	var field := field_manager.field_at(cell)
	if field != null:
		EventBus.entity_selected.emit(&"field", field.id)
		return
	EventBus.selection_cleared.emit()


## Step 7 debug: route between the road access cells of two buildings.
func _show_debug_route(from_id: int, to_id: int) -> void:
	var from_building := building_manager.get_building(from_id)
	var to_building := building_manager.get_building(to_id)
	if from_building == null or to_building == null:
		return
	var from_cell := world_grid.adjacent_road_cell(from_building.cells)
	var to_cell := world_grid.adjacent_road_cell(to_building.cells)
	var path: Array[Vector2i] = []
	if from_cell != WorldGrid.INVALID_CELL and to_cell != WorldGrid.INVALID_CELL:
		path = pathfinding_service.find_path(from_cell, to_cell)
	if path.is_empty():
		EventBus.build_rejected.emit("No road connection between buildings")
	EventBus.debug_path_result.emit(path, not path.is_empty())


func _apply_drag_tool_at(cell: Vector2i) -> void:
	if cell == WorldGrid.INVALID_CELL:
		return
	# Fill the gap when the mouse moves faster than one cell per frame.
	var cells := _segment_cells(_last_drag_cell, cell)
	_last_drag_cell = cell
	var roads_changed := false
	for c in cells:
		match mode:
			MODE_ROAD:
				roads_changed = _place_road(c) or roads_changed
			MODE_DEMOLISH:
				roads_changed = _demolish(c) or roads_changed
	if roads_changed:
		EventBus.roads_changed.emit()


func _place_road(cell: Vector2i) -> bool:
	var data := world_grid.get_cell(cell)
	if data == null or data.is_road or not data.is_buildable:
		return false
	if not economy_manager.try_spend(GameDB.get_road(&"dirt").cost, "road"):
		return false
	data.is_road = true
	data.road_id = &"dirt"
	data.is_buildable = false
	return true


## Returns true only when a road cell was removed (callers then broadcast
## roads_changed); building/field removal is broadcast by their managers.
func _demolish(cell: Vector2i) -> bool:
	var building := building_manager.building_at(cell)
	if building != null:
		building_manager.remove_building(building.id)
		return false
	var field := field_manager.field_at(cell)
	if field != null:
		field_manager.remove_field(field.id)
		return false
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
