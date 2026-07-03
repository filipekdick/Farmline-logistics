extends MultiMeshInstance3D
## Presentation only: mirrors road cells from the authoritative WorldGrid.
## Rebuilds the whole multimesh on roads_changed (64x64 max, cheap enough).

@export var world_grid: WorldGrid
@export var road_material: Material

## Height of the road slab above the ground plane.
const ROAD_THICKNESS := 0.08


func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(world_grid.cell_size, ROAD_THICKNESS, world_grid.cell_size)
	mesh.material = road_material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	EventBus.roads_changed.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	var cells := world_grid.get_road_cells()
	multimesh.instance_count = cells.size()
	for i in cells.size():
		var origin := world_grid.cell_to_world_center(cells[i])
		origin.y = ROAD_THICKNESS / 2.0
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, origin))
