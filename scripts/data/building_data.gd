class_name BuildingData
extends RefCounted
## State of one placed building. Pure data; the scene node that renders it
## is owned by BuildingManager.

var id: int = -1
var def_id: StringName
var origin_cell: Vector2i
var cells: Array[Vector2i] = []
## item_id (StringName) -> stored amount (int).
var storage: Dictionary = {}


func get_def() -> BuildingDef:
	return GameDB.get_building(def_id)


func get_stored(item_id: StringName) -> int:
	return storage.get(item_id, 0)


func storage_space_left(item_id: StringName) -> int:
	var cap: int = get_def().storage_capacity.get(item_id, 0)
	return maxi(cap - get_stored(item_id), 0)
