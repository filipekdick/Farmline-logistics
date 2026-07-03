class_name FieldManager
extends Node
## Owns all FieldData and the field placement rules: a dragged rectangle
## of free buildable cells with at least one cell adjacent to a road.

const MAX_FIELD_CELLS := 64

@export var world_grid: WorldGrid
@export var field_root: Node3D

var _fields: Dictionary = {}  # id (int) -> FieldData
var _nodes: Dictionary = {}  # id (int) -> MeshInstance3D
var _next_id: int = 1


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
	material.albedo_color = Color(0.45, 0.33, 0.22)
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
