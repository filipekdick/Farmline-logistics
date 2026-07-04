class_name BuildingManager
extends Node
## Owns all BuildingData and the placement rules: rectangular footprint on
## free buildable cells, no overlap, at least one orthogonally adjacent
## road cell. Instantiates the placeholder scene for presentation.

## Height of the floating storage bar above a building's origin.
const STORAGE_BAR_HEIGHT := 3.9

@export var world_grid: WorldGrid
@export var building_root: Node3D
@export var economy_manager: EconomyManager

var _buildings: Dictionary = {}  # id (int) -> BuildingData
var _nodes: Dictionary = {}  # id (int) -> Node3D
var _next_id: int = 1


func get_building(id: int) -> BuildingData:
	return _buildings.get(id)


func get_all() -> Array:
	return _buildings.values()


func building_at(cell: Vector2i) -> BuildingData:
	var data := world_grid.get_cell(cell)
	if data == null or data.building_id < 0:
		return null
	return _buildings.get(data.building_id)


## First building whose def id matches, or null.
func find_by_def(def_id: StringName) -> BuildingData:
	for building in _buildings.values():
		if building.def_id == def_id:
			return building
	return null


func place_building(def_id: StringName, origin: Vector2i) -> bool:
	var def := GameDB.get_building(def_id)
	if def == null:
		return false
	var cells := _footprint_cells(origin, def.footprint)
	if cells.size() != def.footprint.x * def.footprint.y:
		EventBus.build_rejected.emit("Out of bounds")
		return false
	for cell in cells:
		if not world_grid.get_cell(cell).is_buildable:
			EventBus.build_rejected.emit("Blocked: cells not free")
			return false
	if not world_grid.any_adjacent_road(cells):
		EventBus.build_rejected.emit("%s needs an adjacent road" % def.display_name)
		return false
	if not economy_manager.try_spend(def.cost, def.display_name):
		return false

	var data := BuildingData.new()
	data.id = _next_id
	_next_id += 1
	data.def_id = def_id
	data.origin_cell = origin
	data.cells = cells
	# Producer buildings start with a full stock of what they provide.
	for item_id in def.produces_items:
		data.storage[item_id] = def.storage_capacity.get(item_id, 0)
	for cell in cells:
		var wc := world_grid.get_cell(cell)
		wc.building_id = data.id
		wc.is_buildable = false
	_buildings[data.id] = data

	if def.scene:
		var node: Node3D = def.scene.instantiate()
		node.position = _footprint_center(origin, def.footprint)
		building_root.add_child(node)
		_nodes[data.id] = node
		if not def.storage_capacity.is_empty():
			var bar := StorageBar.new()
			node.add_child(bar)
			bar.position = Vector3(0, STORAGE_BAR_HEIGHT, 0)
			bar.setup(data)

	EventBus.building_placed.emit(data)
	return true


func remove_building(id: int) -> void:
	var data: BuildingData = _buildings.get(id)
	if data == null:
		return
	for cell in data.cells:
		var wc := world_grid.get_cell(cell)
		wc.building_id = -1
		wc.is_buildable = true
	_buildings.erase(id)
	if _nodes.has(id):
		_nodes[id].queue_free()
		_nodes.erase(id)
	EventBus.building_removed.emit(data)


## World position of the visual center of a footprint.
func _footprint_center(origin: Vector2i, footprint: Vector2i) -> Vector3:
	var center := world_grid.cell_to_world_center(origin)
	center.x += (footprint.x - 1) * world_grid.cell_size / 2.0
	center.z += (footprint.y - 1) * world_grid.cell_size / 2.0
	return center


## Footprint cells that fall inside the grid (caller checks the count).
func _footprint_cells(origin: Vector2i, footprint: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in footprint.y:
		for x in footprint.x:
			var cell := origin + Vector2i(x, y)
			if world_grid.is_in_bounds(cell):
				cells.append(cell)
	return cells
