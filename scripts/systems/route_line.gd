class_name RouteLine
extends MeshInstance3D
## Presentation only: draws a polyline over a sequence of grid cells,
## slightly above the roads. Used for the debug route (Step 7) and the
## selected vehicle's route (Step 11).

@export var world_grid: WorldGrid
@export var color := Color(1.0, 0.85, 0.2)

var _mesh := ImmediateMesh.new()


func _ready() -> void:
	mesh = _mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material_override = material


func show_cells(cells: Array[Vector2i]) -> void:
	_mesh.clear_surfaces()
	if cells.size() < 2:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for cell in cells:
		_mesh.surface_add_vertex(world_grid.cell_to_world_center(cell) + Vector3(0, 0.25, 0))
	_mesh.surface_end()


func clear() -> void:
	_mesh.clear_surfaces()
