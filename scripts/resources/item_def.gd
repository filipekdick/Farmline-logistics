class_name ItemDef
extends Resource
## Definition of a transportable/sellable item (input or produce).

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
## Money credited per unit when a consumer building receives it.
@export var base_price: int = 0
## Tint used by cargo indicators and storage bars.
@export var color: Color = Color.WHITE
