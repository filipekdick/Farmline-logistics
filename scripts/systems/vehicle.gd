class_name Vehicle
extends Node3D
## Visual agent for one VehicleData: drives along cell-center waypoints
## at the def speed, turning smoothly toward the movement direction.
## Emits arrived when the last waypoint is reached. Owned by
## VehicleManager; holds no gameplay rules.

signal arrived(vehicle_id: int)

const TURN_SPEED := 10.0
const BOB_FREQUENCY := 14.0
const BOB_AMPLITUDE := 0.02

var data: VehicleData

var _world_grid: WorldGrid
var _waypoints: Array[Vector3] = []
var _waypoint_index := 0
var _moving := false
var _target_yaw := 0.0
var _bob_time := 0.0
var _cargo_material := StandardMaterial3D.new()
var _shown_cargo_id: StringName = &""

@onready var _body: Node3D = get_node_or_null("Body")
@onready var _cargo_box: MeshInstance3D = get_node_or_null("CargoBox")
@onready var _body_rest_y: float = _body.position.y if _body != null else 0.0


func _ready() -> void:
	if _cargo_box != null:
		_cargo_box.material_override = _cargo_material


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
	_update_bob(delta)
	_update_cargo_visual()


## Slight suspension bob while driving.
func _update_bob(delta: float) -> void:
	if _body == null:
		return
	if _moving:
		_bob_time += delta * BOB_FREQUENCY
		_body.position.y = _body_rest_y + sin(_bob_time) * BOB_AMPLITUDE
	else:
		_body.position.y = _body_rest_y


func _update_cargo_visual() -> void:
	if _cargo_box == null or data == null:
		return
	_cargo_box.visible = data.cargo_amount > 0
	if data.cargo_amount > 0 and data.cargo_id != _shown_cargo_id:
		_shown_cargo_id = data.cargo_id
		var item := GameDB.get_item(data.cargo_id)
		if item != null:
			_cargo_material.albedo_color = item.color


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
