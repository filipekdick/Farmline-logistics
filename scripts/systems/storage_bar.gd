class_name StorageBar
extends Node3D
## Flat fill bar floating above a building, showing the stored amount of
## the building's first storage item. Lies horizontally so the top-down
## camera reads it. Presentation only: polls BuildingData each frame.

const WIDTH := 2.4
const DEPTH := 0.35

var _building: BuildingData
var _item_id: StringName = &""
var _fill: MeshInstance3D


func setup(building: BuildingData) -> void:
	_building = building
	var capacities: Dictionary = building.get_def().storage_capacity
	if capacities.is_empty():
		queue_free()
		return
	_item_id = capacities.keys()[0]

	var background := MeshInstance3D.new()
	var background_mesh := BoxMesh.new()
	background_mesh.size = Vector3(WIDTH + 0.1, 0.04, DEPTH + 0.1)
	var background_material := StandardMaterial3D.new()
	background_material.albedo_color = Color(0.12, 0.12, 0.12, 1.0)
	background_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	background_mesh.material = background_material
	background.mesh = background_mesh
	add_child(background)

	_fill = MeshInstance3D.new()
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(WIDTH, 0.06, DEPTH)
	var fill_material := StandardMaterial3D.new()
	var item := GameDB.get_item(_item_id)
	fill_material.albedo_color = item.color if item != null else Color.WHITE
	fill_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_mesh.material = fill_material
	_fill.mesh = fill_mesh
	_fill.position.y = 0.03
	add_child(_fill)


func _process(_delta: float) -> void:
	if _building == null or _fill == null:
		return
	var capacity: int = _building.get_def().storage_capacity.get(_item_id, 0)
	var ratio := 0.0
	if capacity > 0:
		ratio = clampf(float(_building.get_stored(_item_id)) / capacity, 0.0, 1.0)
	_fill.scale.x = maxf(ratio, 0.001)
	# Keep the fill anchored to the left edge as it scales.
	_fill.position.x = -WIDTH * (1.0 - ratio) / 2.0
	_fill.visible = ratio > 0.0
