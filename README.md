# Farmline Logistics

Farmline Logistics is a top-down 3D farm logistics management prototype built in Godot.
The player designs a road-connected farm network, places buildings and fields, and watches
vehicles move inputs and crops through a simple production chain.

## Current State

The project is an MVP focused on one complete logistics loop:

- Build roads, fields, and four building types.
- Deliver fertilizer from a Supply Depot to a field.
- Grow wheat over time.
- Move harvested wheat to a Silo.
- Move stored wheat to a Market.
- Earn money when wheat is sold.

The implementation follows the MVP plan in [docs/MVP_PLAN.md](docs/MVP_PLAN.md).
The broader product vision is in [docs/PROJECT_VISION.md](docs/PROJECT_VISION.md).

## Requirements

- Godot 4.x.
- Project target in `project.godot`: Godot 4.3.
- Last local validation was run with Godot 4.7 headless.

## How To Run

Open the repository folder in Godot and run the main scene:

```text
res://scenes/main/Main.tscn
```

From a terminal, a basic headless load check can be run with:

```bash
godot --headless --path . --quit
```

## Basic Controls

- WASD / arrow keys: pan camera.
- Mouse drag: pan camera.
- Mouse wheel: zoom.
- Esc: select mode.
- R: road tool.
- F: field tool.
- X: demolish tool.
- T: debug drive selected idle vehicle to hovered road cell.
- J: debug fertilizer job.

Buildings are placed from the in-game build menu. Select a field and use the
selection panel to plant wheat.

## Repository Layout

- `scenes/`: Godot scenes.
- `scripts/data/`: pure simulation data objects.
- `scripts/resources/`: Resource definition classes.
- `scripts/systems/`: gameplay managers and simulation systems.
- `scripts/ui/`: UI panels and notifications.
- `data/`: `.tres` content definitions for crops, items, buildings, roads, and vehicles.
- `docs/`: planning, vision, and manual QA documents.

## Architecture Summary

The logical grid is the source of truth. Visual nodes present and interact with
state, but gameplay data lives in data objects and managers. Content is
data-driven through Godot Resources so new crops, vehicles, roads, items, and
buildings can be added without rewriting the core loop.

## Manual Testing

Use [docs/MANUAL_TEST_PLAN.md](docs/MANUAL_TEST_PLAN.md) before merging changes
that touch gameplay, UI, resources, or scenes.
