extends Node
## Static content database. Loads definition Resources (items, crops,
## vehicles, buildings, roads) from res://data/ and exposes lookup by id.

var items: Dictionary = {}
var crops: Dictionary = {}
var vehicles: Dictionary = {}
var buildings: Dictionary = {}
var roads: Dictionary = {}


func _ready() -> void:
	_load_dir("res://data/items", items)
	_load_dir("res://data/crops", crops)
	_load_dir("res://data/vehicles", vehicles)
	_load_dir("res://data/buildings", buildings)
	_load_dir("res://data/roads", roads)
	print("GameDB loaded — items: %s, crops: %s, vehicles: %s, buildings: %s, roads: %s" % [
		items.keys(), crops.keys(), vehicles.keys(), buildings.keys(), roads.keys()])


func get_item(id: StringName) -> ItemDef:
	return _lookup(items, id, "item")


func get_crop(id: StringName) -> CropDef:
	return _lookup(crops, id, "crop")


func get_vehicle(id: StringName) -> VehicleDef:
	return _lookup(vehicles, id, "vehicle")


func get_building(id: StringName) -> BuildingDef:
	return _lookup(buildings, id, "building")


func get_road(id: StringName) -> RoadDef:
	return _lookup(roads, id, "road")


func _lookup(dict: Dictionary, id: StringName, kind: String) -> Resource:
	if not dict.has(id):
		push_error("GameDB: unknown %s id '%s'" % [kind, id])
		return null
	return dict[id]


func _load_dir(path: String, into: Dictionary) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		push_warning("GameDB: cannot open %s" % path)
		return
	for file in dir.get_files():
		# .remap suffix appears in exported builds.
		if not (file.ends_with(".tres") or file.ends_with(".tres.remap")):
			continue
		var res: Resource = load(path.path_join(file.trim_suffix(".remap")))
		if res == null or not (&"id" in res) or res.id == StringName():
			push_warning("GameDB: skipping %s (no id)" % file)
			continue
		into[res.id] = res
