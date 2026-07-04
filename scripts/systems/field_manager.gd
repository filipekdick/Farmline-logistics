class_name FieldManager
extends Node
## Owns all FieldData: placement rules (a dragged rectangle of free
## buildable cells with at least one cell adjacent to a road) and the
## field lifecycle: empty -> waiting_for_input -> growing ->
## ready_to_harvest -> back to waiting_for_input while a crop is set.

const MAX_FIELD_CELLS := 64
const FIELD_CELL_COST := 20

## Field surface colors per lifecycle stage; growing blends soil->crop.
const COLOR_EMPTY := Color(0.45, 0.33, 0.22)
const COLOR_WAITING := Color(0.35, 0.26, 0.18)
const COLOR_GROWING_START := Color(0.42, 0.32, 0.18)
const COLOR_GROWING_END := Color(0.35, 0.62, 0.25)
const COLOR_READY := Color(0.85, 0.72, 0.3)

@export var world_grid: WorldGrid
@export var field_root: Node3D
@export var economy_manager: EconomyManager

var _fields: Dictionary = {}  # id (int) -> FieldData
var _nodes: Dictionary = {}  # id (int) -> MeshInstance3D
var _next_id: int = 1


func _process(delta: float) -> void:
	for field_value in _fields.values():
		var field: FieldData = field_value
		match field.state:
			FieldData.STATE_WAITING_FOR_INPUT:
				if field.required_input > 0 and field.current_input >= field.required_input:
					field.current_input = field.required_input
					_set_state(field, FieldData.STATE_GROWING)
			FieldData.STATE_GROWING:
				var crop := field.get_crop()
				if crop != null:
					field.growth_progress += delta / maxf(crop.growth_time_seconds, 0.01)
					_tint(field, COLOR_GROWING_START.lerp(COLOR_GROWING_END, field.growth_progress))
					if field.growth_progress >= 1.0:
						field.growth_progress = 1.0
						field.pending_output = crop.output_amount_per_cell * field.cells.size()
						_set_state(field, FieldData.STATE_READY_TO_HARVEST)
			FieldData.STATE_READY_TO_HARVEST:
				# All output picked up: start the next cycle automatically.
				if field.pending_output <= 0:
					_start_cycle(field)


## Player picked a crop for an empty field; kicks off the farm loop.
func set_crop(field_id: int, crop_id: StringName) -> void:
	var field: FieldData = _fields.get(field_id)
	if field == null or field.state != FieldData.STATE_EMPTY:
		return
	if GameDB.get_crop(crop_id) == null:
		return
	field.crop_id = crop_id
	_start_cycle(field)


func _start_cycle(field: FieldData) -> void:
	var crop := field.get_crop()
	if crop == null:
		_set_state(field, FieldData.STATE_EMPTY)
		return
	field.required_input = crop.input_amount_per_cell * field.cells.size()
	field.current_input = 0
	field.growth_progress = 0.0
	field.pending_output = 0
	_set_state(field, FieldData.STATE_WAITING_FOR_INPUT)


func _set_state(field: FieldData, state: StringName) -> void:
	field.state = state
	match state:
		FieldData.STATE_EMPTY:
			_tint(field, COLOR_EMPTY)
		FieldData.STATE_WAITING_FOR_INPUT:
			_tint(field, COLOR_WAITING)
		FieldData.STATE_GROWING:
			_tint(field, COLOR_GROWING_START)
		FieldData.STATE_READY_TO_HARVEST:
			_tint(field, COLOR_READY)
	EventBus.field_state_changed.emit(field)


func _tint(field: FieldData, color: Color) -> void:
	var node: MeshInstance3D = _nodes.get(field.id)
	if node == null:
		return
	var material := (node.mesh as PrimitiveMesh).material as StandardMaterial3D
	if material != null:
		material.albedo_color = color


func get_field(id: int) -> FieldData:
	return _fields.get(id)


func get_all() -> Array:
	return _fields.values()


func field_at(cell: Vector2i) -> FieldData:
	var data := world_grid.get_cell(cell)
	if data == null or data.field_id < 0:
		return null
	return _fields.get(data.field_id)


func create_field(rect: Rect2i) -> bool:
	if rect.size.x * rect.size.y > MAX_FIELD_CELLS:
		EventBus.build_rejected.emit("Field too large (max %d cells)" % MAX_FIELD_CELLS)
		return false
	var cells: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			cells.append(Vector2i(x, y))
	for cell in cells:
		var wc := world_grid.get_cell(cell)
		if wc == null:
			EventBus.build_rejected.emit("Out of bounds")
			return false
		if not wc.is_buildable:
			EventBus.build_rejected.emit("Blocked: cells not free")
			return false
	if not world_grid.any_adjacent_road(cells):
		EventBus.build_rejected.emit("Field needs an adjacent road")
		return false
	if not economy_manager.try_spend(FIELD_CELL_COST * cells.size(), "field"):
		return false

	var field := FieldData.new()
	field.id = _next_id
	_next_id += 1
	field.rect = rect
	field.cells = cells
	for cell in cells:
		var wc := world_grid.get_cell(cell)
		wc.field_id = field.id
		wc.is_buildable = false
	_fields[field.id] = field
	_create_visual(field)
	EventBus.field_created.emit(field)
	return true


func remove_field(id: int) -> void:
	var field: FieldData = _fields.get(id)
	if field == null:
		return
	for cell in field.cells:
		var wc := world_grid.get_cell(cell)
		wc.field_id = -1
		wc.is_buildable = true
	_fields.erase(id)
	if _nodes.has(id):
		_nodes[id].queue_free()
		_nodes.erase(id)
	EventBus.field_removed.emit(field)


func _create_visual(field: FieldData) -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(field.rect.size.x, field.rect.size.y) * world_grid.cell_size
	var material := StandardMaterial3D.new()
	material.albedo_color = COLOR_EMPTY
	material.roughness = 1.0
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var center := world_grid.cell_to_world_center(field.rect.position)
	center.x += (field.rect.size.x - 1) * world_grid.cell_size / 2.0
	center.z += (field.rect.size.y - 1) * world_grid.cell_size / 2.0
	center.y = 0.01
	node.position = center
	field_root.add_child(node)
	_nodes[field.id] = node
