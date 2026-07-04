# Manual Test Plan

Use this checklist before pushing gameplay, scene, resource, or UI changes.
Record the Godot version and any failures in the notes section at the bottom.

## Environment

- Project: Farmline Logistics.
- Main scene: `res://scenes/main/Main.tscn`.
- Expected engine: Godot 4.x, project configured for Godot 4.3.
- Last CLI validation command:

```bash
godot --headless --path . --quit
```

Expected result: project loads without script errors and prints the loaded
`GameDB` ids.

## Smoke Test

- [ ] Open the project in Godot.
- [ ] Run `Main.tscn`.
- [ ] Confirm the scene opens without script errors.
- [ ] Confirm the camera starts above the grid.
- [ ] Confirm the debug panel shows FPS, hovered cell, tool, roads, buildings,
      fields, vehicles, and jobs.
- [ ] Move the mouse over the grid and confirm the hover highlight follows the
      expected cell.

## Camera

- [ ] Pan with WASD.
- [ ] Pan with arrow keys.
- [ ] Pan by mouse drag.
- [ ] Zoom in and out with the mouse wheel.
- [ ] Confirm camera movement stays within the intended map bounds.

## Construction

- [ ] Press `R` or click Road.
- [ ] Click-drag several connected road cells.
- [ ] Confirm road visuals match the logical road count in the debug panel.
- [ ] Press `X` or click Demolish.
- [ ] Remove part of the road.
- [ ] Confirm the road visual and count update.
- [ ] Try to place a building without adjacent road access.
- [ ] Confirm placement is rejected with a readable message.
- [ ] Place each MVP building next to a road:
  - [ ] Supply Depot.
  - [ ] Vehicle Depot.
  - [ ] Silo.
  - [ ] Market.
- [ ] Try to overlap buildings.
- [ ] Confirm overlap is rejected.
- [ ] Press `F` or click Field.
- [ ] Drag a field next to a road.
- [ ] Confirm field appears and field count increases.
- [ ] Try to create a field over a building or road.
- [ ] Confirm placement is rejected.

## Selection UI

- [ ] In select mode, click each building.
- [ ] Confirm the selection panel shows building name, id, origin, size, and
      storage where applicable.
- [ ] Click the field.
- [ ] Confirm the selection panel shows size, crop, state, input/growth/output
      details as state changes.
- [ ] Click the truck after placing the Vehicle Depot.
- [ ] Confirm the selection panel shows vehicle state, cell, cargo, and capacity.
- [ ] Click empty ground.
- [ ] Confirm selection panel hides.

## Pathfinding And Vehicles

- [ ] Place a connected road network between all buildings and the field.
- [ ] Confirm the Vehicle Depot spawns one Small Truck.
- [ ] Hover a road cell and press `T`.
- [ ] Confirm an idle truck drives to that road cell.
- [ ] Select two road-connected buildings one after another.
- [ ] Confirm a debug route line appears.
- [ ] Break the road between two buildings.
- [ ] Select them again.
- [ ] Confirm a "No road connection" message appears.

## MVP Farm Loop

- [ ] Build a minimal connected farm:
  - [ ] Supply Depot.
  - [ ] Vehicle Depot.
  - [ ] Silo.
  - [ ] Market.
  - [ ] One field.
  - [ ] Roads connecting all access points.
- [ ] Select the field.
- [ ] Click Plant Wheat.
- [ ] Confirm field state becomes `waiting_for_input`.
- [ ] Confirm fertilizer jobs are created.
- [ ] Watch truck pick up fertilizer from Supply Depot.
- [ ] Confirm truck shows cargo while loaded.
- [ ] Watch truck deliver fertilizer to the field.
- [ ] Confirm field input increases.
- [ ] Confirm field enters `growing`.
- [ ] Wait until field reaches `ready_to_harvest`.
- [ ] Confirm harvest jobs are created.
- [ ] Watch truck move wheat from field to Silo.
- [ ] Confirm Silo storage increases.
- [ ] Watch truck move wheat from Silo to Market.
- [ ] Confirm money increases.
- [ ] Confirm the field starts a new cycle automatically.

## Blocked And Recovery Cases

- [ ] Start a field cycle.
- [ ] Remove a road segment needed for pickup or dropoff.
- [ ] Confirm job becomes blocked or reports no road connection.
- [ ] Reconnect the road network.
- [ ] Confirm blocked jobs are retried or new jobs can proceed.
- [ ] Remove a field with active jobs.
- [ ] Confirm related jobs are cancelled or stop affecting removed data.
- [ ] Remove a Vehicle Depot.
- [ ] Confirm its truck is removed and active jobs do not crash the game.

## Economy

- [ ] Confirm roads reduce money by the dirt road cost per cell.
- [ ] Confirm fields reduce money by field cell cost.
- [ ] Confirm paid buildings reduce money by their configured cost.
- [ ] Try to build more than the available money allows.
- [ ] Confirm construction is rejected with a readable message.
- [ ] Complete at least one wheat sale.
- [ ] Confirm money increases by wheat amount times wheat base price.

## UI And Feedback

- [ ] Confirm build menu buttons match tools and building definitions.
- [ ] Confirm notifications appear for important events.
- [ ] Confirm storage bars update on storage buildings.
- [ ] Confirm route lines do not obscure core gameplay.
- [ ] Confirm debug panel remains readable during the full loop.

## Regression Notes

Date:

Godot version:

Commit:

Result:

Notes:
