class_name CropDef
extends Resource
## Definition of a crop: what a field consumes, how long it grows and
## what it yields. Amounts are per field cell.

@export var id: StringName
@export var display_name: String
@export var growth_time_seconds: float = 30.0
@export var input_item_id: StringName
@export var input_amount_per_cell: int = 1
@export var output_item_id: StringName
@export var output_amount_per_cell: int = 3
