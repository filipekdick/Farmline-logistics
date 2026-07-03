class_name Vehicle
extends Node3D
## Visual agent for one VehicleData: drives along cell-center waypoints
## at the def speed, turning smoothly toward the movement direction.
## Emits arrived when the last waypoint is reached. Owned by
## VehicleManager; holds no gameplay rules.

signal arrived(vehicle_id: int)

const TURN_SPEED := 10.0

var data: VehicleData

var _world_grid: WorldGrid
var _waypoints: Array[Vector3] = []
var _waypoint_index := 0
var _moving := false
var _target_yaw := 0.0


func setup(vehicle_data: VehicleData, world_grid: WorldGrid) -> void:
	data = vehicle_data
	_world_grid = world_grid
	position = _world_grid.cell_to_world_center(data.current_cell)
	_target_yaw = rotation.y


## Start driving along a road-cell path (as returned by PathfindingService).
func drive_path(cells: Array[Vector2i]) -> void:
	data.path = cells.duplicate()
	_waypoints.clear()
	for cell in cells:
		_waypoints.append(_world_grid.cell_to_world_center(cell))
	_waypoint_index = 0
	_moving = not _waypoints.is_empty()
	if not _moving:
		arrived.emit(data.id)


func _process(delta: float) -> void:
	if _moving:
		_advance(data.get_def().speed * delta)
	rotation.y = lerp_angle(rotation.y, _target_yaw, minf(TURN_SPEED * delta, 1.0))


func _advance(budget: float) -> void:
	while budget > 0.0 and _moving:
		var target := _waypoints[_waypoint_index]
		var to_target := target - position
		to_target.y = 0.0
		var distance := to_target.length()
		if distance <= budget:
			position = target
			data.current_cell = data.path[_waypoint_index]
			_waypoint_index += 1
			budget -= distance
			if _waypoint_index >= _waypoints.size():
				_moving = false
				data.path = []
				arrived.emit(data.id)
		else:
			position += to_target * (budget / distance)
			_target_yaw = atan2(to_target.x, to_target.z)
			budget = 0.0
