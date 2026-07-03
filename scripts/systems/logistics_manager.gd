class_name LogisticsManager
extends Node
## The heart of the game: turns transport needs into TransportJobs,
## assigns them to the nearest idle vehicle and moves cargo between
## building storages and fields at pickup/dropoff.
##
## Job flow: pending -> assigned (drive to pickup) -> loading ->
## drive to dropoff -> unloading -> completed -> vehicle returns home.
## Jobs with no road connection are blocked and retried when roads change.

const TRANSFER_TIME := 0.6
const ASSIGN_INTERVAL := 0.5

@export var world_grid: WorldGrid
@export var building_manager: BuildingManager
@export var field_manager: FieldManager
@export var vehicle_manager: VehicleManager

var _jobs: Dictionary = {}  # id (int) -> TransportJob
var _next_job_id: int = 1
## vehicle_id -> seconds left of the current load/unload pause.
var _transfer_timers: Dictionary = {}
var _assign_timer := 0.0


func _ready() -> void:
	vehicle_manager.vehicle_arrived.connect(_on_vehicle_arrived)
	EventBus.roads_changed.connect(_retry_blocked)
	EventBus.building_removed.connect(
		func(building: BuildingData) -> void:
			_cancel_jobs_for(TransportJob.ENTITY_BUILDING, building.id))
	EventBus.field_removed.connect(
		func(field: FieldData) -> void:
			_cancel_jobs_for(TransportJob.ENTITY_FIELD, field.id))
	EventBus.field_state_changed.connect(_on_field_state_changed)
	EventBus.building_placed.connect(func(_b: BuildingData) -> void: _reconcile_needs())


func get_jobs() -> Array:
	return _jobs.values()


## Create as many jobs as needed to move an amount, chunked to what the
## MVP truck can carry per trip.
func request_transport(cargo_id: StringName, amount: int, pickup_kind: StringName,
		pickup_id: int, dropoff_kind: StringName, dropoff_id: int) -> void:
	var chunk: int = GameDB.get_vehicle(&"small_truck").capacity
	while amount > 0:
		var portion := mini(amount, chunk)
		create_job(cargo_id, portion, pickup_kind, pickup_id, dropoff_kind, dropoff_id)
		amount -= portion


func create_job(cargo_id: StringName, amount: int, pickup_kind: StringName,
		pickup_id: int, dropoff_kind: StringName, dropoff_id: int) -> TransportJob:
	var job := TransportJob.new()
	job.id = _next_job_id
	_next_job_id += 1
	job.cargo_id = cargo_id
	job.amount = amount
	job.pickup_kind = pickup_kind
	job.pickup_id = pickup_id
	job.dropoff_kind = dropoff_kind
	job.dropoff_id = dropoff_id
	_jobs[job.id] = job
	EventBus.job_created.emit(job)
	return job


func _process(delta: float) -> void:
	_assign_timer -= delta
	if _assign_timer <= 0.0:
		_assign_timer = ASSIGN_INTERVAL
		_assign_pending()
	for vehicle_id in _transfer_timers.keys().duplicate():
		_transfer_timers[vehicle_id] -= delta
		if _transfer_timers[vehicle_id] <= 0.0:
			_transfer_timers.erase(vehicle_id)
			_on_transfer_done(vehicle_id)


# --- assignment ---------------------------------------------------------

func _assign_pending() -> void:
	for job in _jobs.values():
		match job.status:
			TransportJob.STATUS_PENDING:
				_try_assign(job)
			TransportJob.STATUS_ACTIVE:
				# Vehicle may have been removed with its depot.
				if vehicle_manager.get_vehicle(job.assigned_vehicle_id) == null:
					job.assigned_vehicle_id = -1
					job.status = TransportJob.STATUS_PENDING
					job.note = "vehicle lost"


func _try_assign(job: TransportJob) -> void:
	var access := _access_cell(job.pickup_kind, job.pickup_id)
	if access == WorldGrid.INVALID_CELL:
		_block(job, "no road access at pickup")
		return
	var candidates: Array = []
	for vehicle in vehicle_manager.get_all():
		if vehicle.is_idle() and vehicle.job_id < 0:
			candidates.append(vehicle)
	if candidates.is_empty():
		return  # Stays pending until a vehicle frees up.
	candidates.sort_custom(
		func(a: VehicleData, b: VehicleData) -> bool:
			return _manhattan(a.current_cell, access) < _manhattan(b.current_cell, access))
	for vehicle in candidates:
		if vehicle_manager.drive_to(vehicle.id, access):
			job.status = TransportJob.STATUS_ACTIVE
			job.note = ""
			job.assigned_vehicle_id = vehicle.id
			vehicle.job_id = job.id
			vehicle.state = VehicleData.STATE_MOVING_TO_PICKUP
			EventBus.job_assigned.emit(job)
			return
	_block(job, "no road connection to pickup")


func _retry_blocked() -> void:
	for job in _jobs.values():
		if job.status != TransportJob.STATUS_BLOCKED:
			continue
		var vehicle := vehicle_manager.get_vehicle(job.assigned_vehicle_id)
		if vehicle != null and vehicle.cargo_amount > 0:
			# Blocked mid-route with cargo on board: retry the dropoff leg.
			job.status = TransportJob.STATUS_ACTIVE
			_start_dropoff_leg(job, vehicle)
		else:
			job.status = TransportJob.STATUS_PENDING
			job.note = ""


# --- vehicle arrival / transfer ----------------------------------------

func _on_vehicle_arrived(vehicle_id: int) -> void:
	var vehicle := vehicle_manager.get_vehicle(vehicle_id)
	if vehicle == null or vehicle.job_id < 0:
		return
	match vehicle.state:
		VehicleData.STATE_MOVING_TO_PICKUP:
			vehicle.state = VehicleData.STATE_LOADING
			_transfer_timers[vehicle_id] = TRANSFER_TIME
		VehicleData.STATE_MOVING_TO_DROPOFF:
			vehicle.state = VehicleData.STATE_UNLOADING
			_transfer_timers[vehicle_id] = TRANSFER_TIME


func _on_transfer_done(vehicle_id: int) -> void:
	var vehicle := vehicle_manager.get_vehicle(vehicle_id)
	if vehicle == null:
		return
	match vehicle.state:
		VehicleData.STATE_LOADING:
			_do_pickup(vehicle)
		VehicleData.STATE_UNLOADING:
			_do_dropoff(vehicle)


func _do_pickup(vehicle: VehicleData) -> void:
	var job: TransportJob = _jobs.get(vehicle.job_id)
	if job == null:
		_release_vehicle(vehicle)
		return
	var take := mini(job.amount, vehicle.get_def().capacity)
	take = mini(take, _take_from_pickup(job, take))
	if take <= 0:
		_cancel(job, "nothing to pick up")
		return
	vehicle.cargo_id = job.cargo_id
	vehicle.cargo_amount = take
	_start_dropoff_leg(job, vehicle)


func _start_dropoff_leg(job: TransportJob, vehicle: VehicleData) -> void:
	var access := _access_cell(job.dropoff_kind, job.dropoff_id)
	if access == WorldGrid.INVALID_CELL or not vehicle_manager.drive_to(vehicle.id, access):
		_block(job, "no road connection to dropoff")
		return
	vehicle.state = VehicleData.STATE_MOVING_TO_DROPOFF


func _do_dropoff(vehicle: VehicleData) -> void:
	var job: TransportJob = _jobs.get(vehicle.job_id)
	if job != null:
		_deliver_to_dropoff(job, vehicle.cargo_id, vehicle.cargo_amount)
		job.status = TransportJob.STATUS_COMPLETED
		EventBus.job_completed.emit(job)
	vehicle.cargo_id = &""
	vehicle.cargo_amount = 0
	_release_vehicle(vehicle)


## Remove up to `wanted` cargo units from the pickup entity; returns the
## amount actually taken. Producer buildings never run dry.
func _take_from_pickup(job: TransportJob, wanted: int) -> int:
	if job.pickup_kind == TransportJob.ENTITY_BUILDING:
		var building := building_manager.get_building(job.pickup_id)
		if building == null:
			return 0
		var taken: int
		if building.get_def().produces_items.has(job.cargo_id):
			taken = wanted
			# Keep the displayed stock topped up: an endless MVP source.
			building.storage[job.cargo_id] = building.get_def().storage_capacity.get(job.cargo_id, 0)
		else:
			taken = building.take_stored(job.cargo_id, wanted)
		EventBus.storage_changed.emit(building)
		return taken
	var field := field_manager.get_field(job.pickup_id)
	if field == null:
		return 0
	var from_field: int = mini(wanted, field.pending_output)
	field.pending_output -= from_field
	return from_field


func _deliver_to_dropoff(job: TransportJob, cargo_id: StringName, amount: int) -> void:
	if job.dropoff_kind == TransportJob.ENTITY_BUILDING:
		var building := building_manager.get_building(job.dropoff_id)
		if building == null:
			return
		if building.consumes(cargo_id):
			EventBus.item_sold.emit(cargo_id, amount)
			EventBus.storage_changed.emit(building)
		else:
			var accepted := building.add_stored(cargo_id, amount)
			if accepted < amount:
				job.note = "%d units lost (storage full)" % (amount - accepted)
			EventBus.storage_changed.emit(building)
			# Push stored goods onward when a consumer for them exists
			# (silo -> market in the MVP chain).
			_ensure_sale_jobs(building)
		return
	var field := field_manager.get_field(job.dropoff_id)
	if field != null:
		field.current_input += amount


# --- automatic farm loop (Step 10) --------------------------------------

func _on_field_state_changed(field: FieldData) -> void:
	match field.state:
		FieldData.STATE_WAITING_FOR_INPUT:
			_ensure_input_jobs(field)
		FieldData.STATE_READY_TO_HARVEST:
			_ensure_harvest_jobs(field)


## Re-check every outstanding need. Called when a building appears so
## fields/storages that were stuck (no depot, no silo, no market yet)
## get their jobs created.
func _reconcile_needs() -> void:
	for field in field_manager.get_all():
		_on_field_state_changed(field)
	for building in building_manager.get_all():
		_ensure_sale_jobs(building)


## Idempotent: creates only the input amount not yet delivered or on the
## way, so repeated calls never duplicate jobs.
func _ensure_input_jobs(field: FieldData) -> void:
	var crop := field.get_crop()
	if crop == null:
		return
	var needed := field.required_input - field.current_input \
			- _amount_in_dropoff_jobs(crop.input_item_id, TransportJob.ENTITY_FIELD, field.id)
	if needed <= 0:
		return
	var source := _find_producer(crop.input_item_id)
	if source == null:
		EventBus.build_rejected.emit("No building provides %s" % crop.input_item_id)
		return
	request_transport(crop.input_item_id, needed,
		TransportJob.ENTITY_BUILDING, source.id, TransportJob.ENTITY_FIELD, field.id)


func _ensure_harvest_jobs(field: FieldData) -> void:
	var crop := field.get_crop()
	if crop == null:
		return
	var outstanding := field.pending_output \
			- _amount_in_pickup_jobs(crop.output_item_id, TransportJob.ENTITY_FIELD, field.id)
	if outstanding <= 0:
		return
	var destination := _find_storage(crop.output_item_id)
	if destination == null:
		EventBus.build_rejected.emit("No storage accepts %s" % crop.output_item_id)
		return
	request_transport(crop.output_item_id, outstanding,
		TransportJob.ENTITY_FIELD, field.id, TransportJob.ENTITY_BUILDING, destination.id)


## Move a storing building's stock to a consumer (silo -> market).
func _ensure_sale_jobs(building: BuildingData) -> void:
	var def := building.get_def()
	for item_id in building.storage.keys():
		if def.produces_items.has(item_id):
			continue  # Producers keep their stock as a source.
		var consumer := _find_consumer(item_id)
		if consumer == null:
			continue
		var outstanding: int = building.get_stored(item_id) \
				- _amount_in_pickup_jobs(item_id, TransportJob.ENTITY_BUILDING, building.id)
		if outstanding > 0:
			request_transport(item_id, outstanding,
				TransportJob.ENTITY_BUILDING, building.id,
				TransportJob.ENTITY_BUILDING, consumer.id)


func _find_producer(item_id: StringName) -> BuildingData:
	for building in building_manager.get_all():
		if building.get_def().produces_items.has(item_id):
			return building
	return null


func _find_storage(item_id: StringName) -> BuildingData:
	for building in building_manager.get_all():
		var def: BuildingDef = building.get_def()
		if def.accepts_items.has(item_id) and def.storage_capacity.has(item_id):
			return building
	return null


func _find_consumer(item_id: StringName) -> BuildingData:
	for building in building_manager.get_all():
		if building.consumes(item_id):
			return building
	return null


func _is_live(job: TransportJob) -> bool:
	return job.status == TransportJob.STATUS_PENDING \
			or job.status == TransportJob.STATUS_ACTIVE \
			or job.status == TransportJob.STATUS_BLOCKED


## Total cargo still heading to a dropoff entity in live jobs.
func _amount_in_dropoff_jobs(cargo_id: StringName, kind: StringName, entity_id: int) -> int:
	var total := 0
	for job in _jobs.values():
		if _is_live(job) and job.cargo_id == cargo_id \
				and job.dropoff_kind == kind and job.dropoff_id == entity_id:
			total += job.amount
	return total


## Total cargo still to be picked up from an entity in live jobs.
func _amount_in_pickup_jobs(cargo_id: StringName, kind: StringName, entity_id: int) -> int:
	var total := 0
	for job in _jobs.values():
		if _is_live(job) and job.cargo_id == cargo_id \
				and job.pickup_kind == kind and job.pickup_id == entity_id:
			total += job.amount
	return total


# --- helpers ------------------------------------------------------------

func _release_vehicle(vehicle: VehicleData) -> void:
	vehicle.job_id = -1
	var depot := building_manager.get_building(vehicle.home_depot_id)
	if depot != null:
		var access := world_grid.adjacent_road_cell(depot.cells)
		if access != WorldGrid.INVALID_CELL and vehicle_manager.drive_to(vehicle.id, access):
			vehicle.state = VehicleData.STATE_RETURNING_TO_DEPOT
			return
	vehicle.state = VehicleData.STATE_IDLE


func _block(job: TransportJob, reason: String) -> void:
	job.status = TransportJob.STATUS_BLOCKED
	job.note = reason
	EventBus.job_blocked.emit(job)


func _cancel(job: TransportJob, reason: String) -> void:
	job.status = TransportJob.STATUS_CANCELLED
	job.note = reason
	var vehicle := vehicle_manager.get_vehicle(job.assigned_vehicle_id)
	if vehicle != null and vehicle.job_id == job.id:
		vehicle.cargo_id = &""
		vehicle.cargo_amount = 0
		_release_vehicle(vehicle)


func _cancel_jobs_for(kind: StringName, entity_id: int) -> void:
	for job in _jobs.values():
		if job.status != TransportJob.STATUS_PENDING and job.status != TransportJob.STATUS_ACTIVE \
				and job.status != TransportJob.STATUS_BLOCKED:
			continue
		if (job.pickup_kind == kind and job.pickup_id == entity_id) \
				or (job.dropoff_kind == kind and job.dropoff_id == entity_id):
			_cancel(job, "entity removed")


func _entity_cells(kind: StringName, entity_id: int) -> Array[Vector2i]:
	if kind == TransportJob.ENTITY_BUILDING:
		var building := building_manager.get_building(entity_id)
		if building != null:
			return building.cells
		return []
	var field := field_manager.get_field(entity_id)
	if field != null:
		return field.cells
	return []


func _access_cell(kind: StringName, entity_id: int) -> Vector2i:
	var cells := _entity_cells(kind, entity_id)
	if cells.is_empty():
		return WorldGrid.INVALID_CELL
	return world_grid.adjacent_road_cell(cells)


func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## Debug: J creates a manual fertilizer job (supply depot -> first field).
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		var depot := building_manager.find_by_def(&"supply_depot")
		var fields := field_manager.get_all()
		if depot == null or fields.is_empty():
			EventBus.build_rejected.emit("Debug job: needs a supply depot and a field")
			return
		create_job(&"fertilizer", 10,
			TransportJob.ENTITY_BUILDING, depot.id,
			TransportJob.ENTITY_FIELD, fields[0].id)
