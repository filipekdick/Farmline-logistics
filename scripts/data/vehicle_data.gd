class_name VehicleData
extends RefCounted
## State of one vehicle. Pure data; the Vehicle node that renders and
## moves it is owned by VehicleManager.

const STATE_IDLE := &"idle"
const STATE_MOVING_TO_PICKUP := &"moving_to_pickup"
const STATE_LOADING := &"loading"
const STATE_MOVING_TO_DROPOFF := &"moving_to_dropoff"
const STATE_UNLOADING := &"unloading"
const STATE_RETURNING_TO_DEPOT := &"returning_to_depot"

var id: int = -1
var vehicle_type_id: StringName = &"small_truck"
## Building id of the Vehicle Depot that spawned this vehicle.
var home_depot_id: int = -1
var current_cell: Vector2i
var path: Array[Vector2i] = []
var state: StringName = STATE_IDLE
var cargo_id: StringName = &""
var cargo_amount: int = 0
var job_id: int = -1


func get_def() -> VehicleDef:
	return GameDB.get_vehicle(vehicle_type_id)


func is_idle() -> bool:
	return state == STATE_IDLE or state == STATE_RETURNING_TO_DEPOT
