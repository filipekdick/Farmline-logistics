# MVP Plan: Farm Logistics Simulator

Architecture decisions and guardrails live in `CLAUDE.md` at the repo root.
This file only holds the step sequence. Read the section for the step the
session prompt asks for.

## Step 0: Project foundation
Goal: Godot 4.x project that opens without errors with the skeleton in place.
Files: full folder structure, `Main.tscn` with tree
`GameRoot > {CameraRig, WorldRoot, Systems, UI}`, empty autoloads
`event_bus.gd` and `game_db.gd`, placeholder materials.
Accept: runs without errors, tree assembled, autoloads load empty.
Manual test: open, run, clean console.

## Step 1: Top-down camera
Files: `scripts/systems/camera_rig.gd`.
Behavior: pan (WASD and drag), zoom with limits, ortho or low FOV.
Accept: smooth pan and zoom, within limits.
Manual test: move and zoom without escaping the bounds.

## Step 2: Logical grid and cell picking
Files: `scripts/data/world_cell.gd`, `scripts/systems/world_grid.gd`.
Behavior: ground raycast resolves to a cell, hover highlights, coordinate in
the debug panel.
Accept: hover highlights the right cell; coordinate displayed.
Manual test: move the mouse and read the cell in the debug panel.

## Step 3: Road tool
Files: `scripts/systems/build_controller.gd`, visuals synced to the logical grid.
Behavior: click-drag marks `is_road`, demolish clears it, buildable validation.
Accept: place and remove; logical and visual match.
Manual test: draw a mesh of roads and erase part of it.

## Step 4: Resources and GameDB
Files: `scripts/resources/{item_def,crop_def,vehicle_def,building_def,road_def}.gd`,
`.tres` for fertilizer, wheat, small_truck, the 4 buildings, dirt road;
`game_db.gd` loads everything and exposes lookup by id.
Accept: `GameDB.get_crop(&"wheat")` returns the Resource.
Manual test: run and check the loaded ids in the console.

## Step 5: Buildings and selection
Files: `scripts/systems/building_manager.gd`, `scripts/data/building_data.gd`,
placeholder building scenes, `SelectionPanel`.
Behavior: footprint validated, no overlap, requires an adjacent road.
Accept: places all 4; overlap and isolation blocked; selection shows info.
Manual test: try to overlap and try to place isolated from any road.

## Step 6: Fields
Files: `scripts/systems/field_manager.gd`, `scripts/data/field_data.gd`.
Behavior: rectangle drag creates `FieldData` (cells, crop_id, state=empty),
adjacent to a road.
Accept: drag creates a field; state visible in the selection panel.
Manual test: create a field and see state "empty".

## Step 7: Pathfinding service
Files: `scripts/systems/pathfinding_service.gd` (wraps `AStarGrid2D`),
rebuild when roads change, `find_path(from, to) -> Array[Vector2i]`.
Accept: finds a path between connected buildings; reports absence when
disconnected.
Manual test: click two buildings and see the line; cut the road and see the
warning.

## Step 8: Vehicle and movement
Files: `scenes/vehicles/SmallTruck.tscn`, `scripts/systems/vehicle.gd`,
`scripts/systems/vehicle_manager.gd`, `scripts/data/vehicle_data.gd`.
Behavior: states Idle/MovingToPickup/Loading/MovingToDropoff/Unloading/
ReturningToDepot. Spawns at the Vehicle Depot. Interpolates center to center.
Accept: truck spawns at the depot and drives a debug path smoothly.
Manual test: send it along a fixed path and watch.

## Step 9: Jobs and logistics
Files: `scripts/data/transport_job.gd`, `scripts/systems/logistics_manager.gd`,
storage on buildings, EventBus signals (`job_created`, `job_assigned`,
`job_completed`).
Behavior: pending queue, assigns to the nearest idle vehicle, storages update
on pickup/dropoff.
Accept: a manual fertilizer job runs the full cycle and completes.
Manual test: create a job from debug and follow the lifecycle.

## Step 10: Close the farm loop (MVP deliverable)
Files: field state machine, `scripts/systems/economy_manager.gd`, `TopBar`.
Behavior: choosing wheat fires a fertilizer job; on completion, Growing;
a timer leads to ReadyToHarvest; fires a harvest job and then a sale job;
EconomyManager credits money.
Accept: with the 4 buildings, roads and one field, the loop runs autonomously
and money goes up.
Manual test: build the minimal farm, select wheat, touch nothing, watch the
money climb.

## Step 11: Readability and satisfaction pass
Files: FX, SFX, Notifications.
Behavior: field color per stage, storage bars, cargo icon, route line, SFX,
notifications. Optional upgrade: replace interpolation with `Curve3D`
sampling over the same cell centers.
Accept: the loop is understandable without debug; watching it is pleasant.
Manual test: visual QA via screenshot.

---

## Post-MVP (do not build before Step 10 is done)
Save/load. Then: second crop, second input, second vehicle, second road,
processing building, advanced logistics.
