extends PanelContainer
## Bottom-right info panel for the selected entity. Polls live data from
## the owning manager each frame while visible; hides when the entity is
## removed or the selection is cleared.

@export var building_manager: BuildingManager
@export var field_manager: FieldManager
@export var vehicle_manager: VehicleManager

var _kind: StringName = &""
var _id: int = -1
var _label: Label
## One "Plant <crop>" button per crop in GameDB; shown for empty fields.
var _plant_buttons: HBoxContainer


func _ready() -> void:
	custom_minimum_size = Vector2(280, 120)
	var box := VBoxContainer.new()
	add_child(box)
	_label = Label.new()
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_label)
	_plant_buttons = HBoxContainer.new()
	_plant_buttons.visible = false
	box.add_child(_plant_buttons)
	for crop_id in GameDB.crops:
		var button := Button.new()
		button.text = "Plant %s" % GameDB.crops[crop_id].display_name
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_plant_pressed.bind(crop_id))
		_plant_buttons.add_child(button)
	visible = false
	EventBus.entity_selected.connect(_on_selected)
	EventBus.selection_cleared.connect(_clear)
	EventBus.building_removed.connect(_on_building_removed)
	EventBus.field_removed.connect(_on_field_removed)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 12)


func _process(_delta: float) -> void:
	if not visible:
		return
	match _kind:
		&"building":
			_show_building()
		&"field":
			_show_field()
		&"vehicle":
			_show_vehicle()
	_plant_buttons.visible = (
		_kind == &"field"
		and field_manager.get_field(_id) != null
		and field_manager.get_field(_id).state == FieldData.STATE_EMPTY)


func _on_selected(kind: StringName, id: int) -> void:
	_kind = kind
	_id = id
	visible = true


func _on_building_removed(building: BuildingData) -> void:
	if _kind == &"building" and building.id == _id:
		_clear()


func _on_field_removed(field: FieldData) -> void:
	if _kind == &"field" and field.id == _id:
		_clear()


func _on_plant_pressed(crop_id: StringName) -> void:
	if _kind == &"field":
		field_manager.set_crop(_id, crop_id)


func _clear() -> void:
	_kind = &""
	_id = -1
	visible = false
	_plant_buttons.visible = false


func _show_building() -> void:
	var building := building_manager.get_building(_id)
	if building == null:
		_clear()
		return
	var def := building.get_def()
	var lines: Array[String] = [
		"%s  (#%d)" % [def.display_name, building.id],
		"Origin: (%d, %d)  Size: %dx%d" % [
			building.origin_cell.x, building.origin_cell.y,
			def.footprint.x, def.footprint.y],
	]
	if def.storage_capacity.is_empty() and not def.accepts_items.is_empty():
		lines.append("Consumes deliveries instantly")
	for item_id in def.storage_capacity:
		lines.append("%s: %d / %d" % [
			item_id, building.get_stored(item_id), def.storage_capacity[item_id]])
	_label.text = "\n".join(lines)


func _show_field() -> void:
	var field := field_manager.get_field(_id)
	if field == null:
		_clear()
		return
	var crop_text := String(field.crop_id) if field.crop_id != StringName() else "none"
	var lines: Array[String] = [
		"Field  (#%d)" % field.id,
		"Size: %dx%d (%d cells)" % [field.rect.size.x, field.rect.size.y, field.cells.size()],
		"Crop: %s" % crop_text,
		"State: %s" % field.state,
	]
	if field.state == FieldData.STATE_WAITING_FOR_INPUT:
		lines.append("Input: %d / %d" % [field.current_input, field.required_input])
	elif field.state == FieldData.STATE_GROWING:
		lines.append("Growth: %d%%" % roundi(field.growth_progress * 100.0))
	elif field.state == FieldData.STATE_READY_TO_HARVEST:
		lines.append("Waiting pickup: %d" % field.pending_output)
	_label.text = "\n".join(lines)


func _show_vehicle() -> void:
	var vehicle := vehicle_manager.get_vehicle(_id)
	if vehicle == null:
		_clear()
		return
	var def := vehicle.get_def()
	var cargo_text := "empty"
	if vehicle.cargo_amount > 0:
		cargo_text = "%s x%d" % [vehicle.cargo_id, vehicle.cargo_amount]
	var lines: Array[String] = [
		"%s  (#%d)" % [def.display_name, vehicle.id],
		"State: %s" % vehicle.state,
		"Cell: (%d, %d)" % [vehicle.current_cell.x, vehicle.current_cell.y],
		"Cargo: %s (cap %d)" % [cargo_text, def.capacity],
	]
	_label.text = "\n".join(lines)
