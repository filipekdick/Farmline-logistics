extends PanelContainer
## Bottom-left toolbar. Static tool buttons plus one button per building
## loaded in GameDB, so new buildings appear here with no code changes.

@export var build_controller: BuildController

var _buttons: Dictionary = {}  # key (String) -> Button
var _group := ButtonGroup.new()


func _ready() -> void:
	var box := HBoxContainer.new()
	add_child(box)
	_add_button(box, "select", "Select (Esc)")
	_add_button(box, "road", "Road (R) $%d" % GameDB.get_road(&"dirt").cost)
	_add_button(box, "field", "Field (F)")
	var def_ids := GameDB.buildings.keys()
	def_ids.sort()
	for def_id in def_ids:
		var def: BuildingDef = GameDB.buildings[def_id]
		_add_button(box, "building:%s" % def_id, "%s $%d" % [def.display_name, def.cost])
	_add_button(box, "demolish", "Demolish (X)")
	EventBus.build_mode_changed.connect(_on_mode_changed)
	_on_mode_changed(build_controller.mode, build_controller.building_def_id)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 12)


func _add_button(box: HBoxContainer, key: String, label: String) -> void:
	var button := Button.new()
	button.text = label
	button.toggle_mode = true
	button.button_group = _group
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(_on_button_pressed.bind(key))
	box.add_child(button)
	_buttons[key] = button


func _on_button_pressed(key: String) -> void:
	if key.begins_with("building:"):
		build_controller.set_mode(
			BuildController.MODE_BUILDING, StringName(key.get_slice(":", 1)))
	else:
		build_controller.set_mode(StringName(key))


func _on_mode_changed(mode: StringName, building_def_id: StringName) -> void:
	var key := String(mode)
	if mode == BuildController.MODE_BUILDING:
		key = "building:%s" % building_def_id
	if _buttons.has(key):
		_buttons[key].button_pressed = true
