# Farmline Logistics — Architecture and Guardrails

Top-down 3D agricultural logistics simulator in **Godot 4.3** (GDScript).
The MVP step sequence lives in `docs/MVP_PLAN.md`. This file defines the
architecture decisions that apply to every step.

## Principles

1. **The logical grid is authoritative.** All gameplay state lives in data
   objects (`WorldGrid`, `WorldCell`, `FieldData`, ...), never in the scene
   tree. 3D nodes are presentation and interaction only.
2. **Strict layer separation:**
   - Visual Nodes = presentation and input
   - Data Objects (`scripts/data/`) = game state (RefCounted, no Node)
   - Managers (`scripts/systems/`) = rules and coordination (Nodes in `Main.tscn`)
   - Resources (`scripts/resources/` + `.tres` in `data/`) = content definitions
3. **Signals via EventBus.** Systems do not reference each other directly for
   events; they emit and listen to signals on the `EventBus` autoload. Signals
   are added when the step that uses them is implemented, never earlier.
4. **Only 2 autoloads in the MVP:** `EventBus` and `GameDB`. Managers live
   inside `Main.tscn` under `Systems`. Do not promote managers to autoloads.
5. **Data-driven content.** New content (crop, vehicle, building, road, item)
   is added as a `.tres` Resource, not as new code.
6. **Debug visibility first.** Every new feature exposes state in the
   DebugPanel (cell, jobs, vehicle/field states) before getting pretty UI.
7. **MVP scope is locked.** 1 crop (wheat), 1 input (fertilizer), 1 vehicle
   (small_truck), 1 road (dirt), 4 buildings. Nothing beyond that before
   Step 10 is done.

## Scene tree (Main.tscn)

```
GameRoot (Node3D)
├── CameraRig (Node3D) > Camera3D
├── WorldRoot (Node3D) > Ground, FieldRoot, BuildingRoot, VehicleRoot, FXRoot
├── Systems (Node)     > managers (WorldGrid, BuildController, ...)
└── UI (CanvasLayer)   > TopBar, BuildMenu, SelectionPanel, DebugPanel
```

## Conventions

- Grid: cells are `Vector2i`, origin (0,0) at the corner, `cell_size = 2.0`
  world units. Default grid is 64x64. World<->cell conversion is centralized
  in `WorldGrid` — no other script does that math.
- Content ids: snake_case `StringName` (`&"wheat"`, `&"small_truck"`).
- Scripts: snake_case; classes with `class_name` in PascalCase; scenes in
  PascalCase.
- No physics for mouse picking: use math intersection with the y=0 plane
  (`Plane(Vector3.UP, 0)`), simpler and deterministic.
- Pathfinding is `AStarGrid2D` wrapped in `PathfindingService` (Step 7);
  vehicles only drive on `is_road` cells.
- No automated tests for now; each step has a manual test described in the
  plan.

## What NOT to do

- Do not use the visual tree as the source of truth.
- Do not add seasons, weather, multiple crops/vehicles/roads, save/load or
  advanced economy before Step 10.
- Do not refactor systems outside the scope of the current step.
