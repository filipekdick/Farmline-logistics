extends PanelContainer
## Bottom-right info panel for the selected entity. Polls live data from
## the owning manager each frame while visible; hides when the entity is
## removed or the selection is cleared.

@export var building_manager: BuildingManager

var _kind: StringName = &""
var _id: int = -1
var _label: Label


func _ready() -> void:
	custom_minimum_size = Vector2(280, 120)
	_label = Label.new()
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	add_child(_label)
	visible = false
	EventBus.entity_selected.connect(_on_selected)
	EventBus.selection_cleared.connect(_clear)
	EventBus.building_removed.connect(_on_building_removed)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 12)


func _process(_delta: float) -> void:
	if not visible:
		return
	match _kind:
		&"building":
			_show_building()


func _on_selected(kind: StringName, id: int) -> void:
	_kind = kind
	_id = id
	visible = true


func _on_building_removed(building: BuildingData) -> void:
	if _kind == &"building" and building.id == _id:
		_clear()


func _clear() -> void:
	_kind = &""
	_id = -1
	visible = false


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
