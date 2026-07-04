# Project Vision: Farmline Logistics

## High Concept

Farmline Logistics is a top-down 3D farm logistics management game about building
and watching a small agricultural transport network work.

The player places roads, fields, depots, storage buildings, vehicles, and market
connections on a grid-based map. Crops require inputs, grow over time, are
harvested, stored, transported, and sold. The central satisfaction is not manual
driving or realistic agronomy; it is designing a readable logistics machine and
watching vehicles move through it.

The game should feel calm, readable, modular, visually satisfying, systemic but
not overwhelming, and easy to expand with new content.

## Design Pillars

### Build The Network

Roads are the gameplay network, not decoration. Player decisions should center
on arranging roads, fields, and buildings so vehicles can move efficiently.

### Watch The Flow

The simulation should be satisfying to observe. Vehicles should visibly carry
cargo, turn smoothly, show route feedback, trigger clear notifications, and make
storage or field progress understandable at a glance.

### Simple Rules, Expandable Systems

The first playable version intentionally keeps content small:

- 1 crop.
- 1 input.
- 1 output.
- 1 road type.
- 1 vehicle type.
- 4 core buildings.

The architecture should support later expansion without rewriting the core
systems.

### Logistics First, Farming Second

Farming is the production source, but logistics is the main toy. The core loop is:

```text
Build -> Produce -> Request Transport -> Vehicle Moves -> Storage Updates -> Sell -> Improve Layout
```

## Target Experience

Genre: top-down 3D management, logistics, and farming simulation.

Camera: semi-fixed top-down 3D camera with pan and zoom. Optional rotation can
come later if it does not reduce readability.

Visual direction:

- Clean terrain.
- Soft colors.
- Modular roads.
- Fields with visible growth stages.
- Buildings with simple readable silhouettes.
- Small vehicles with clear cargo feedback.
- Minimal realism and strong visual clarity.

Player fantasy: the player designs a farm-logistics machine and watches it work.

## MVP Gameplay Loop

1. Player places roads.
2. Player places a field.
3. Player places a Supply Depot.
4. Player places a Vehicle Depot.
5. Player places a Silo.
6. Player places a Market.
7. Player connects everything by road.
8. Player selects wheat for the field.
9. Field requests fertilizer.
10. Vehicle moves fertilizer from Supply Depot to field.
11. Field grows.
12. Field becomes ready to harvest.
13. Vehicle moves wheat from field to Silo.
14. Vehicle moves wheat from Silo to Market.
15. Player earns money.
16. Player expands or improves the layout.

## MVP Content

| Type | MVP Content | Purpose |
| --- | --- | --- |
| Input | Fertilizer | Required by wheat fields |
| Crop output | Wheat | Produced by fields |
| Currency | Money | Earned by selling wheat |
| Road | Dirt Road | Vehicle path network |
| Vehicle | Small Truck | Moves fertilizer and wheat |
| Building | Supply Depot | Provides fertilizer |
| Building | Vehicle Depot | Spawns trucks |
| Building | Silo | Stores wheat |
| Building | Market | Consumes wheat and pays money |

Seeds, water, fuel, maintenance, wages, weather, seasons, workers, and contracts
are out of MVP scope.

## Core Systems

### World Grid

The simulation uses a logical 2D grid (`Vector2i`) while rendering in 3D.
Each cell can track terrain, roads, field reference, building reference,
occupancy/build permissions, and path cost.

The logical grid is authoritative. Scene nodes should never be the source of
truth for gameplay state.

### Construction

MVP construction tools:

- Road tool: click-drag to place road cells.
- Field tool: drag a rectangle to create a field.
- Building tool: place selected building on valid cells.
- Demolish tool: remove roads, buildings, or fields.

Placement rules:

- Roads require empty terrain.
- Buildings and fields require free buildable cells.
- Buildings and fields cannot overlap.
- Buildings and fields require adjacent road access.
- Vehicles can only drive on roads.

### Fields

MVP field lifecycle:

```text
empty -> waiting_for_input -> growing -> ready_to_harvest -> waiting_for_input
```

When wheat is selected, the field requests fertilizer. Once fertilizer is
delivered, the field grows over time. When ready, wheat becomes pending output
and logistics creates harvest jobs.

### Logistics

The logistics system converts needs into transport jobs:

- Fertilizer: Supply Depot -> Field.
- Wheat harvest: Field -> Silo.
- Sale: Silo -> Market.

MVP job flow:

```text
pending -> assigned -> moving_to_pickup -> loading -> moving_to_dropoff -> unloading -> completed
```

Blocked jobs should be visible and retried when the road network changes.

### Vehicles

Vehicles are visual agents that execute transport jobs. They use grid pathfinding
over road cells, move from waypoint to waypoint, rotate toward movement, and show
cargo while loaded.

MVP does not need collision avoidance, traffic lanes, fuel, maintenance, or
multi-stop batching.

### Economy

The MVP economy is intentionally simple:

- Player starts with money.
- Roads, fields, and buildings cost money.
- Selling wheat gives money.
- No loans, market fluctuation, wages, or maintenance.

## Expansion Roadmap

### Stabilization

- Save/load.
- Better build previews.
- Validation for Resource definitions.
- Clearer blocked-job feedback.
- Cleanup of debug actions into a dedicated debug system.

### Content Expansion

- Second crop.
- Second input.
- Second vehicle.
- Second road type.
- Processing building.
- Longer production chain.

### Systems Expansion

- Vehicle priorities.
- Multiple depots.
- Road speed differences.
- Storage pressure and overflow handling.
- Job batching and multi-stop routing.
- Contracts or external orders.

### Later Simulation Depth

- Seasons.
- Weather.
- Soil quality.
- Irrigation.
- Fuel.
- Maintenance.
- Workers.
- Traffic and vehicle avoidance.

## Development Principle

Add complexity in spirals. Each new feature should first preserve the readable
logistics loop, then add depth. The project should avoid becoming a realistic
farming simulator before the transport network is fun to build and watch.
