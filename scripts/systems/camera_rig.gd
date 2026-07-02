class_name CameraRig
extends Node3D
## Top-down camera: WASD/arrow pan, middle/right mouse drag pan, and
## mouse-wheel zoom with limits. The rig moves on the ground plane (y=0);
## the child Camera3D hangs above it at a fixed pitch and variable distance.

@export var pan_speed: float = 30.0
@export var drag_pan_factor: float = 0.0016
@export var pitch_degrees: float = 55.0
@export var zoom_min: float = 8.0
@export var zoom_max: float = 60.0
@export var zoom_step: float = 3.0
@export var zoom_smoothness: float = 10.0
## Limits for the rig position on the XZ plane (world units).
@export var bounds_min: Vector2 = Vector2.ZERO
@export var bounds_max: Vector2 = Vector2(128, 128)

@onready var camera: Camera3D = $Camera3D

var _zoom: float = 24.0
var _target_zoom: float = 24.0
var _dragging: bool = false


func _ready() -> void:
	_apply_zoom()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					_target_zoom = clampf(_target_zoom - zoom_step, zoom_min, zoom_max)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					_target_zoom = clampf(_target_zoom + zoom_step, zoom_min, zoom_max)
			MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
				_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		var drag_scale: float = _zoom * drag_pan_factor
		position += Vector3(-event.relative.x, 0.0, -event.relative.y) * drag_scale
		_clamp_to_bounds()


func _process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector(
		"camera_pan_left", "camera_pan_right", "camera_pan_forward", "camera_pan_back")
	if input_dir != Vector2.ZERO:
		# Scale pan speed with zoom so movement feels constant on screen.
		var speed: float = pan_speed * (0.3 + _zoom / zoom_max)
		position += Vector3(input_dir.x, 0.0, input_dir.y) * speed * delta
		_clamp_to_bounds()

	if not is_equal_approx(_zoom, _target_zoom):
		_zoom = lerpf(_zoom, _target_zoom, 1.0 - exp(-zoom_smoothness * delta))
		_apply_zoom()


func _clamp_to_bounds() -> void:
	position.x = clampf(position.x, bounds_min.x, bounds_max.x)
	position.z = clampf(position.z, bounds_min.y, bounds_max.y)


func _apply_zoom() -> void:
	var pitch: float = deg_to_rad(pitch_degrees)
	camera.position = Vector3(0.0, sin(pitch), cos(pitch)) * _zoom
	camera.rotation = Vector3(-pitch, 0.0, 0.0)
