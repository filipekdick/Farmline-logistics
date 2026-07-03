class_name FieldData
extends RefCounted
## State of one crop field: a rectangle of cells managed as a single
## entity. Pure data; visuals live under FieldRoot via FieldManager.

const STATE_EMPTY := &"empty"
const STATE_WAITING_FOR_INPUT := &"waiting_for_input"
const STATE_GROWING := &"growing"
const STATE_READY_TO_HARVEST := &"ready_to_harvest"

var id: int = -1
var rect: Rect2i
var cells: Array[Vector2i] = []
## Empty until the player selects a crop for the field.
var crop_id: StringName = &""
var state: StringName = STATE_EMPTY
var growth_progress: float = 0.0
## Input units (e.g. fertilizer) needed/delivered for the current cycle.
var required_input: int = 0
var current_input: int = 0
## Harvested output waiting to be picked up by a vehicle.
var pending_output: int = 0


func get_crop() -> CropDef:
	return GameDB.get_crop(crop_id) if crop_id != StringName() else null
