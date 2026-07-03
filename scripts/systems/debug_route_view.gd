extends RouteLine
## Shows the Step 7 debug route between the last two selected buildings.
## Clears when the selection is cleared or the road network changes
## (the drawn line would be stale).


func _ready() -> void:
	super()
	EventBus.debug_path_result.connect(_on_result)
	EventBus.selection_cleared.connect(clear)
	EventBus.roads_changed.connect(clear)


func _on_result(path: Array[Vector2i], found: bool) -> void:
	if found:
		show_cells(path)
	else:
		clear()
