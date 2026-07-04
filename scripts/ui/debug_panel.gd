extends Label
## Minimal debug readout. Each system appends its state here as the MVP
## steps land: FPS, hovered cell, active tool, road/building counts and
## the last rejected build reason.

@export var world_grid: WorldGrid
@export var vehicle_manager: VehicleManager
@export var logistics_manager: LogisticsManager

## How many of the most recent jobs to list.
const MAX_JOB_LINES := 5

var _hovered_cell: Vector2i = WorldGrid.INVALID_CELL
var _mode: StringName = &"select"
var _mode_building: StringName = &""
var _building_count: int = 0
var _field_count: int = 0
var _last_message: String = ""


func _ready() -> void:
	EventBus.cell_hovered.connect(_on_cell_hovered)
	EventBus.build_mode_changed.connect(_on_build_mode_changed)
	EventBus.building_placed.connect(func(_b: BuildingData) -> void: _building_count += 1)
	EventBus.building_removed.connect(func(_b: BuildingData) -> void: _building_count -= 1)
	EventBus.field_created.connect(func(_f: FieldData) -> void: _field_count += 1)
	EventBus.field_removed.connect(func(_f: FieldData) -> void: _field_count -= 1)
	EventBus.build_rejected.connect(func(reason: String) -> void: _last_message = reason)
	EventBus.debug_path_result.connect(_on_debug_path_result)


func _process(_delta: float) -> void:
	var cell_text := "-"
	if _hovered_cell != WorldGrid.INVALID_CELL:
		cell_text = "(%d, %d)" % [_hovered_cell.x, _hovered_cell.y]
	var mode_text := String(_mode)
	if _mode_building != StringName():
		mode_text += ":" + String(_mode_building)
	var lines: Array[String] = [
		"FPS: %d" % Engine.get_frames_per_second(),
		"Cell: %s" % cell_text,
		"Tool: %s   [R]oad [F]ield [X] demolish [Esc] select [T] debug drive" % mode_text,
		"Roads: %d   Buildings: %d   Fields: %d" % [
			world_grid.get_road_cells().size(), _building_count, _field_count],
	]
	for vehicle in vehicle_manager.get_all():
		var cargo_text := ""
		if vehicle.cargo_amount > 0:
			cargo_text = "  %s x%d" % [vehicle.cargo_id, vehicle.cargo_amount]
		lines.append("Truck #%d: %s @(%d, %d)%s" % [
			vehicle.id, vehicle.state, vehicle.current_cell.x, vehicle.current_cell.y,
			cargo_text])
	var jobs: Array = logistics_manager.get_jobs()
	lines.append("Jobs: %d   [J] debug fertilizer job" % jobs.size())
	for i in range(maxi(jobs.size() - MAX_JOB_LINES, 0), jobs.size()):
		lines.append("  " + jobs[i].describe())
	if not _last_message.is_empty():
		lines.append("Last: %s" % _last_message)
	text = "\n".join(lines)


func _on_cell_hovered(cell: Vector2i) -> void:
	_hovered_cell = cell


func _on_build_mode_changed(mode: StringName, building_def_id: StringName) -> void:
	_mode = mode
	_mode_building = building_def_id


func _on_debug_path_result(path: Array[Vector2i], found: bool) -> void:
	if found:
		_last_message = "Debug path: %d cells" % path.size()
