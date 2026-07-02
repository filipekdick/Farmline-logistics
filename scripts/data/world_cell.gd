class_name WorldCell
extends RefCounted
## State of a single logical grid cell. Pure data: the visual layer reads
## from here, never the other way around.

var terrain_type: StringName = &"grass"
var road_id: StringName = &""
var field_id: int = -1
var building_id: int = -1
var is_buildable: bool = true
var is_road: bool = false
var path_cost: float = 1.0
