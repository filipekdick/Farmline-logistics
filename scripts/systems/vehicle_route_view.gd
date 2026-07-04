extends RouteLine
## Draws the remaining route of the currently selected vehicle (Step 11).

@export var vehicle_manager: VehicleManager

var _vehicle_id: int = -1


func _ready() -> void:
	super()
	EventBus.entity_selected.connect(_on_selected)
	EventBus.selection_cleared.connect(_on_cleared)


func _process(_delta: float) -> void:
	if _vehicle_id < 0:
		return
	var vehicle := vehicle_manager.get_vehicle(_vehicle_id)
	if vehicle == null:
		_on_cleared()
		return
	if vehicle.path.is_empty():
		clear()
		return
	# Only the part of the path still ahead of the vehicle.
	var start := vehicle.path.find(vehicle.current_cell)
	show_cells(vehicle.path.slice(maxi(start, 0)))


func _on_selected(kind: StringName, id: int) -> void:
	if kind == &"vehicle":
		_vehicle_id = id
	else:
		_on_cleared()


func _on_cleared() -> void:
	_vehicle_id = -1
	clear()
