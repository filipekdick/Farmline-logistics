extends VBoxContainer
## Top-right stack of transient messages so the loop is readable without
## the debug panel. Each message fades out after a few seconds.

const MAX_MESSAGES := 6
const LIFETIME := 3.5
const FADE_TIME := 0.6


func _ready() -> void:
	custom_minimum_size = Vector2(320, 0)
	alignment = BoxContainer.ALIGNMENT_BEGIN
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_END
	EventBus.field_state_changed.connect(_on_field_state_changed)
	EventBus.item_sold.connect(_on_item_sold)
	EventBus.job_blocked.connect(_on_job_blocked)
	EventBus.build_rejected.connect(_post)


func _on_field_state_changed(field: FieldData) -> void:
	match field.state:
		FieldData.STATE_WAITING_FOR_INPUT:
			_post("Field #%d requests %d input" % [field.id, field.required_input])
		FieldData.STATE_GROWING:
			_post("Field #%d is growing" % field.id)
		FieldData.STATE_READY_TO_HARVEST:
			_post("Field #%d ready to harvest" % field.id)


func _on_item_sold(item_id: StringName, amount: int) -> void:
	var item := GameDB.get_item(item_id)
	if item != null:
		_post("+$%d — sold %d %s" % [amount * item.base_price, amount, item.display_name])


func _on_job_blocked(job: TransportJob) -> void:
	_post("Job #%d blocked: %s" % [job.id, job.note])


func _post(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	while get_child_count() > MAX_MESSAGES:
		get_child(0).free()
	var tween := label.create_tween()
	tween.tween_interval(LIFETIME)
	tween.tween_property(label, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(label.queue_free)
