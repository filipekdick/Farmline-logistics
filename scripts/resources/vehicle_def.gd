class_name VehicleDef
extends Resource
## Definition of a vehicle type.

@export var id: StringName
@export var display_name: String
## Movement speed in world units per second.
@export var speed: float = 6.0
@export var capacity: int = 20
@export var allowed_cargo: Array[StringName] = []
@export var scene: PackedScene
