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


## Store up to the capacity; returns the amount actually accepted.
func add_stored(item_id: StringName, amount: int) -> int:
	var accepted := mini(amount, storage_space_left(item_id))
	if accepted > 0:
		storage[item_id] = get_stored(item_id) + accepted
	return accepted


## Remove up to the stored amount; returns the amount actually taken.
func take_stored(item_id: StringName, amount: int) -> int:
	var taken := mini(amount, get_stored(item_id))
	if taken > 0:
		storage[item_id] = get_stored(item_id) - taken
	return taken


## True when this building consumes the item on delivery instead of
## storing it (accepts it but has no storage capacity for it).
func consumes(item_id: StringName) -> bool:
	var def := get_def()
	return def.accepts_items.has(item_id) and not def.storage_capacity.has(item_id)
