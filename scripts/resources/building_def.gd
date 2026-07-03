class_name BuildingDef
extends Resource
## Definition of a building type. A building with storage capacity for an
## item stores it; a building that accepts an item but has no capacity for
## it is a consumer (sells/consumes on delivery, e.g. the market).

@export var id: StringName
@export var display_name: String
## Footprint in grid cells (width x height).
@export var footprint: Vector2i = Vector2i(2, 2)
@export var cost: int = 0
@export var scene: PackedScene
## item_id (StringName) -> max stored amount (int).
@export var storage_capacity: Dictionary = {}
@export var accepts_items: Array[StringName] = []
## Items this building provides endlessly (MVP: the supply depot's
## fertilizer never runs out).
@export var produces_items: Array[StringName] = []
