class_name VehicleManager
extends Node
## Owns all VehicleData and their Vehicle nodes. Spawns one small truck
## per Vehicle Depot on its road access cell. Exposes drive_to() for the
## logistics layer and a debug drive (T over a road cell).

signal vehicle_arrived(vehicle_id: int)

@export var world_grid: WorldGrid
@export var pathfinding_service: PathfindingService
@export var vehicle_root: Node3D

var _vehicles: Dictionary = {}  # id (int) -> VehicleData
var _nodes: Dictionary = {}  # id (int) -> Vehicle
var _next_id: int = 1


func _ready() -> void:
	EventBus.building_placed.connect(_on_building_placed)
	EventBus.building_removed.connect(_on_building_removed)


func get_vehicle(id: int) -> VehicleData:
	return _vehicles.get(id)


func get_all() -> Array:
	return _vehicles.values()


func vehicle_at(cell: Vector2i) -> VehicleData:
	for vehicle in _vehicles.values():
		if vehicle.current_cell == cell:
			return vehicle
	return null


func first_idle() -> VehicleData:
	for vehicle in _vehicles.values():
		if vehicle.is_idle():
			return vehicle
	return null


func set_state(vehicle_id: int, state: StringName) -> void:
	var vehicle: VehicleData = _vehicles.get(vehicle_id)
	if vehicle != null:
		vehicle.state = state


## Path the vehicle to a road cell and start driving. Returns false when
## no road connection exists. Arrival is reported via vehicle_arrived.
func drive_to(vehicle_id: int, target_cell: Vector2i) -> bool:
	var vehicle: VehicleData = _vehicles.get(vehicle_id)
	if vehicle == null:
		return false
	var path := pathfinding_service.find_path(vehicle.current_cell, target_cell)
	if path.is_empty():
		return false
	_nodes[vehicle_id].drive_path(path)
	return true


func spawn_vehicle(type_id: StringName, depot: BuildingData) -> VehicleData:
	var def := GameDB.get_vehicle(type_id)
	var spawn_cell := world_grid.adjacent_road_cell(depot.cells)
	if def == null or def.scene == null or spawn_cell == WorldGrid.INVALID_CELL:
		push_warning("VehicleManager: cannot spawn %s at depot %d" % [type_id, depot.id])
		return null
	var data := VehicleData.new()
	data.id = _next_id
	_next_id += 1
	data.vehicle_type_id = type_id
	data.home_depot_id = depot.id
	data.current_cell = spawn_cell
	var node: Vehicle = def.scene.instantiate()
	vehicle_root.add_child(node)
	node.setup(data, world_grid)
	node.arrived.connect(_on_node_arrived)
	_vehicles[data.id] = data
	_nodes[data.id] = node
	return data


func _on_building_placed(building: BuildingData) -> void:
	if building.def_id == &"vehicle_depot":
		spawn_vehicle(&"small_truck", building)


func _on_building_removed(building: BuildingData) -> void:
	for vehicle_id in _vehicles.keys().duplicate():
		if _vehicles[vehicle_id].home_depot_id == building.id:
			_nodes[vehicle_id].queue_free()
			_nodes.erase(vehicle_id)
			_vehicles.erase(vehicle_id)


func _on_node_arrived(vehicle_id: int) -> void:
	# Debug drives end back in idle; the logistics layer overrides this
	# by reacting to vehicle_arrived and setting the next state.
	var vehicle: VehicleData = _vehicles.get(vehicle_id)
	if vehicle != null and vehicle.job_id < 0:
		vehicle.state = VehicleData.STATE_IDLE
	vehicle_arrived.emit(vehicle_id)


## Debug: T sends the first idle vehicle to the hovered road cell.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		var cell := world_grid.hovered_cell
		var cell_data := world_grid.get_cell(cell)
		if cell_data == null or not cell_data.is_road:
			EventBus.build_rejected.emit("Debug drive: hover a road cell and press T")
			return
		var vehicle := first_idle()
		if vehicle == null:
			EventBus.build_rejected.emit("Debug drive: no idle vehicle")
			return
		if drive_to(vehicle.id, cell):
			vehicle.state = VehicleData.STATE_MOVING_TO_DROPOFF
		else:
			EventBus.build_rejected.emit("Debug drive: no road connection")
