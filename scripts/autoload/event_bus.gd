extends Node
## Global signal hub for decoupled communication between systems.
## Systems emit and connect here instead of referencing each other directly.
## Signals are added incrementally as each MVP step needs them.

## Emitted by WorldGrid when the cell under the mouse changes.
## Carries WorldGrid.INVALID_CELL when the pointer leaves the grid.
signal cell_hovered(cell: Vector2i)

## Emitted by BuildController whenever road cells are added or removed (Step 3).
signal roads_changed

## Emitted by BuildController when the active build tool changes (Step 3).
## building_def_id is only set when mode is &"building" (Step 5).
signal build_mode_changed(mode: StringName, building_def_id: StringName)

## Emitted by BuildingManager after a building is placed (Step 5).
signal building_placed(building: BuildingData)

## Emitted by BuildingManager after a building is removed (Step 5).
signal building_removed(building: BuildingData)

## Emitted when a placement attempt is rejected, with a readable reason (Step 5).
signal build_rejected(reason: String)

## Emitted by FieldManager after a field is created (Step 6).
signal field_created(field: FieldData)

## Emitted by FieldManager after a field is removed (Step 6).
signal field_removed(field: FieldData)

## Selection broadcast (Step 5). kind is &"building", &"field" or
## &"vehicle" (Step 8). id is the entity id within its manager.
signal entity_selected(kind: StringName, id: int)

## Emitted when clicking empty ground in select mode (Step 5).
signal selection_cleared

## Debug route between the last two selected buildings (Step 7).
## found is false when they are not connected by roads.
signal debug_path_result(path: Array[Vector2i], found: bool)

## Job lifecycle broadcasts from LogisticsManager (Step 9).
signal job_created(job: TransportJob)
signal job_assigned(job: TransportJob)
signal job_completed(job: TransportJob)
signal job_blocked(job: TransportJob)

## Emitted whenever a building's storage contents change (Step 9).
signal storage_changed(building: BuildingData)

## Emitted by FieldManager on every field lifecycle transition (Step 10).
signal field_state_changed(field: FieldData)

## Emitted by LogisticsManager when a consumer building receives goods;
## EconomyManager turns this into money (Step 10).
signal item_sold(item_id: StringName, amount: int)
