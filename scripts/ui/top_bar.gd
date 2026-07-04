extends PanelContainer
## Top-center resource bar: money plus the total stored amount of every
## item defined in GameDB, summed across all building storages.

@export var economy_manager: EconomyManager
@export var building_manager: BuildingManager

var _label: Label


func _ready() -> void:
	_label = Label.new()
	add_child(_label)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 8)


func _process(_delta: float) -> void:
	var parts: Array[String] = ["Money: $%d" % economy_manager.money]
	for item_id in GameDB.items:
		var total := 0
		for building in building_manager.get_all():
			total += building.get_stored(item_id)
		parts.append("%s: %d" % [GameDB.items[item_id].display_name, total])
	_label.text = "    ".join(parts)