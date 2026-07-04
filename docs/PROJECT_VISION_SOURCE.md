WorkinWorking Title: Farmline Logistics  
1\. High Concept  
Farmline Logistics is a top-down 3D farm logistics management game inspired by the intersection of agricultural planning and transport network optimization.  
The player builds fields, roads, depots, warehouses, and production buildings on a grid-based map. Crops require inputs, grow over time, are harvested, stored, transported, and sold. The core satisfaction comes from watching vehicles smoothly move through the road network the player designed, carrying goods between buildings and fields.  
The game should feel:

* Calm  
* Readable  
* Modular  
* Visually satisfying  
* Systemic but not overwhelming  
* Easy to expand through new crops, vehicles, buildings, roads, and production chains

The first goal is not to build a full farming simulator. The first goal is to build a small but functional logistics loop that can later grow in complexity.

---

2\. Design Pillars  
2.1 Build the Network  
The player creates a farm layout using roads, fields, and buildings. Roads are not decorative: they define the logistics network.  
The first major player question is:  
*“How do I arrange my farm so vehicles can move efficiently?”*  
2.2 Watch the Flow  
Vehicles should be pleasant to watch. Even if the simulation is simple, the player should feel satisfaction from seeing trucks, tractors, or small utility vehicles moving along roads, picking up inputs, delivering goods, and returning to depots.  
The game should prioritize visual feedback:

* Vehicles visibly carrying cargo  
* Smooth turning  
* Small dust trails  
* Storage fill bars  
* Field growth stages  
* Clear route lines  
* Pleasant construction sounds  
* Subtle animations on buildings and fields

2.3 Simple Rules, Expandable Systems  
The MVP should use a small number of content types:

* 1 crop  
* 1 road type  
* 1 vehicle type  
* 3 or 4 buildings  
* 1 basic production chain

The architecture should support future expansion without rewriting the core systems.  
2.4 Logistics First, Farming Second  
The game is not initially about realistic agronomy. Farming is the source of production, but logistics is the main toy.  
The core loop is:  
**Build → Produce → Request Transport → Vehicle Moves → Storage Updates → Sell/Process → Improve Layout**

---

3\. Target Experience

Genre

Top-down 3D management / logistics / farming sim.

Camera

Fixed or semi-fixed top-down 3D camera with:

* Pan  
* Zoom  
* Optional rotation later  
* Clear grid-based placement

Visual Style

Simple low-poly or stylized 3D.

Recommended direction:

* Clean terrain  
* Soft colors  
* Modular roads  
* Fields with visible crop rows  
* Buildings with simple silhouettes  
* Vehicles with exaggerated readability  
* Minimal realism  
* Strong visual clarity

Player Fantasy

The player is not manually driving vehicles. The player is designing a farm-logistics machine.

The pleasure should come from building a system and watching it work.

---

4\. Core Gameplay Loop

4.1 MVP Loop

1. Player places a field.  
2. Player places a supply depot.  
3. Player places a silo or warehouse.  
4. Player places a market/export point.  
5. Player connects everything with roads.  
6. Player selects a crop for the field.  
7. The field requests inputs.  
8. A vehicle takes the input from the depot to the field.  
9. The field grows over time.  
10. The field becomes ready to harvest.  
11. A vehicle transports harvested goods to the silo.  
12. A vehicle transports goods from the silo to the market.  
13. Player earns money.  
14. Player expands the farm.

4.2 MVP Resources

For the first playable version:

| Resource | Type | Purpose |
| ----- | ----- | ----- |
| Fertilizer | Input | Delivered from Supply Depot to Field |
| Wheat | Crop Output | Produced by Field |
| Money | Abstract Currency | Earned by selling Wheat |

Optional simplification:

* Seeds are assumed and do not need transport in MVP.  
* Water is ignored in MVP.  
* Fuel is ignored in MVP.

4.3 MVP Buildings

| Building | Role |
| ----- | ----- |
| Supply Depot | Provides fertilizer |
| Field | Produces wheat after receiving input |
| Silo | Stores wheat |
| Market / Export Point | Consumes wheat and gives money |
| Vehicle Depot | Spawns and stores vehicles |

For an even smaller prototype, Supply Depot and Vehicle Depot can be merged into one “Farm Depot”.

4.4 MVP Vehicles

Only one vehicle type:

| Vehicle | Role |
| ----- | ----- |
| Small Farm Truck | Moves fertilizer and wheat along roads |

Vehicle behavior:

* Has cargo capacity  
* Has current task  
* Has origin and destination  
* Uses road pathfinding  
* Moves visually along cell-center waypoints  
* Loads and unloads instantly in MVP

---

5\. Scope Definition

5.1 MVP Included

The MVP should include:

* Grid-based map  
* Basic terrain  
* Road placement  
* Building placement  
* Field placement  
* One crop: wheat  
* One input: fertilizer  
* One output: wheat  
* One vehicle type  
* Basic road pathfinding  
* Vehicle task assignment  
* Simple field growth timer  
* Basic storage quantities  
* Basic money system  
* Basic UI for build tools and resource counters  
* Save/load if possible, but not mandatory for first internal prototype

5.2 MVP Excluded

The MVP should not include:

* Seasons  
* Weather  
* Soil chemistry  
* Crop rotation  
* Multiple crop types  
* Multiple road types  
* Multiple vehicle types  
* Vehicle collision avoidance  
* Traffic signals  
* Workers  
* Animal husbandry  
* Multiplayer  
* Procedural maps  
* Advanced economy  
* Contracts  
* Detailed maintenance  
* Fuel simulation  
* Complex production chains  
* Mod support

These can be added later in spiral development.

---

6\. Core Systems

6.1 World Grid System

The game should use a logical 2D grid even though the visuals are 3D.

Each cell is addressed by `Vector2i`.

Example:

Vector2i(10, 4\)

Each grid cell can contain:

* Terrain type  
* Road type  
* Field reference  
* Building reference  
* Occupancy state  
* Build permissions  
* Pathfinding cost

Recommended approach:

* Use a custom `WorldGrid` data model for gameplay logic.  
* Use Godot `GridMap` or instanced scenes for visual representation.  
* Do not rely on the visual scene tree as the source of truth.

The logical grid should be authoritative.

Example Cell Data

class\_name WorldCell

var terrain\_type: StringName \= &"grass"

var road\_id: StringName \= &""

var field\_id: int \= \-1

var building\_id: int \= \-1

var is\_buildable: bool \= true

var is\_road: bool \= false

var path\_cost: float \= 1.0

---

6.2 Construction System

The construction system should allow the player to place:

* Roads  
* Fields  
* Buildings

Build Modes

Recommended MVP build modes:

| Mode | Description |
| ----- | ----- |
| Road Tool | Click and drag to place road cells |
| Field Tool | Drag rectangle to create field |
| Building Tool | Place selected building on valid cells |
| Demolish Tool | Remove roads/buildings/fields |

Placement Rules

Basic rules:

* Roads can be placed on empty terrain.  
* Buildings require a rectangular footprint.  
* Fields require a rectangular footprint.  
* Buildings must not overlap other buildings or fields.  
* Fields must not overlap buildings.  
* Vehicles can only drive on road cells.  
* Buildings must connect to at least one adjacent road cell.

Future Rules

Later, construction can support:

* Road upgrade  
* Road type selection  
* Curved visual roads  
* Bridges  
* Gates  
* Decorative objects  
* Terrain restrictions  
* Cost by terrain type

---

6.3 Field System

Fields are rectangular groups of cells controlled as one entity.

Field States

MVP field lifecycle:

Empty → WaitingForInput → Growing → ReadyToHarvest → Harvested

Field Data

class\_name FieldData

var id: int

var cells: Array\[Vector2i\]

var crop\_id: StringName \= &"wheat"

var state: StringName \= &"empty"

var growth\_progress: float \= 0.0

var required\_fertilizer: int \= 10

var current\_fertilizer: int \= 0

var expected\_yield: int \= 30

MVP Behavior

* When crop is selected, field requests fertilizer.  
* Logistics system creates a delivery task.  
* When fertilizer is delivered, the field starts growing.  
* Growth progresses over time.  
* When growth reaches 100%, field requests harvest transport.  
* Harvested wheat is transported to silo.

Future Expansion

Later field complexity may include:

* Soil quality  
* pH  
* Nitrogen  
* Moisture  
* Crop rotation  
* Seasons  
* Weeds  
* Pests  
* Disease  
* Irrigation  
* Machinery requirements  
* Harvest windows  
* Crop perishability

---

6.4 Logistics System

The logistics system is the heart of the game.

It converts production needs into transport jobs.

MVP Transport Job

A transport job contains:

class\_name TransportJob

var id: int

var cargo\_id: StringName

var amount: int

var pickup\_entity\_id: int

var dropoff\_entity\_id: int

var status: StringName \= &"pending"

var assigned\_vehicle\_id: int \= \-1

Job Types

MVP:

* Deliver fertilizer from Supply Depot to Field  
* Deliver wheat from Field to Silo  
* Deliver wheat from Silo to Market

Future:

* Deliver seeds  
* Deliver fuel  
* Deliver water  
* Deliver animal feed  
* Move processed goods  
* Move intermediate goods  
* Support contracts  
* Support priority levels

Job Flow

Need Detected

→ Job Created

→ Vehicle Assigned

→ Vehicle Path Requested

→ Vehicle Moves to Pickup

→ Load Cargo

→ Vehicle Moves to Dropoff

→ Unload Cargo

→ Job Completed

Job Assignment Strategy

MVP strategy:

* Find first idle vehicle.  
* Assign first pending job.  
* Calculate path.  
* Execute.

Later strategy:

* Nearest available vehicle  
* Priority queue  
* Vehicle cargo compatibility  
* Route efficiency  
* Depot balancing  
* Job batching  
* Multi-stop orders

---

6.5 Vehicle System

Vehicles are visual agents that execute transport jobs.

MVP Vehicle States

Idle

MovingToPickup

Loading

MovingToDropoff

Unloading

ReturningToDepot

Vehicle Data

class\_name VehicleData

var id: int

var vehicle\_type\_id: StringName \= &"small\_truck"

var current\_cell: Vector2i

var path: Array\[Vector2i\] \= \[\]

var speed: float \= 4.0

var capacity: int \= 20

var cargo\_id: StringName \= &""

var cargo\_amount: int \= 0

var job\_id: int \= \-1

Movement

Recommended MVP movement:

* Pathfinding returns a list of grid cells.  
* Convert each cell to a 3D world position.  
* Vehicle moves smoothly from waypoint to waypoint.  
* Vehicle rotates toward movement direction.  
* Vehicle does not collide with other vehicles in MVP.

Visual Satisfaction

Add early:

* Smooth acceleration/deceleration  
* Slight bobbing or suspension movement  
* Dust particles on roads  
* Cargo visual indicator  
* Small loading/unloading animation  
* Route preview line when selected  
* Sound effects for loading and delivery

---

6.6 Pathfinding System

For MVP, use grid-based pathfinding rather than full 3D navigation.

Recommended logic:

* Roads are walkable/drivable cells.  
* Non-road cells are blocked.  
* A building is connected through adjacent road cells.  
* Vehicles path from road access point to road access point.  
* Use `AStarGrid2D` or a custom A\* wrapper.

Why Grid Pathfinding?

Because the game is grid-based and road-based. The road network is the gameplay object. A grid path is easier to debug, easier to save, and easier for AI agents to reason about.

MVP Path Rules

* Vehicles only move on road cells.  
* Diagonal movement disabled at first.  
* Roads have equal cost.  
* Recalculate path when a job is assigned.  
* If no path exists, job is marked blocked.

Future Pathfinding

Later additions:

* Different road speeds  
* Dirt road vs gravel vs asphalt  
* One-way roads  
* Bridges  
* Traffic congestion  
* Vehicle avoidance  
* Intersections  
* Traffic lights  
* Time-expanded reservation system  
* Tractors moving inside fields along row paths

---

6.7 Economy System

MVP economy should be intentionally simple.

MVP Rules

* Player starts with money.  
* Roads, fields, buildings, and vehicles cost money.  
* Selling wheat gives money.  
* No loans.  
* No market fluctuation.  
* No maintenance.  
* No wages.

Example MVP Prices

| Item | Value |
| ----- | ----- |
| Starting Money | 10,000 |
| Road Cell | 10 |
| Field Cell | 20 |
| Supply Depot | 500 |
| Silo | 700 |
| Market | Free / prebuilt |
| Small Truck | 1,000 |
| Wheat Sale Price | 5 per unit |

These values are placeholders and should be balanced after the loop feels good.

---

6.8 User Interface

MVP UI should be minimal.

Required UI

* Money counter  
* Fertilizer amount  
* Wheat amount  
* Build menu  
* Selected object panel  
* Vehicle status panel  
* Field status panel  
* Job list debug panel

Debug UI Is Important

Because the project will be developed with AI agents, debug visibility is essential.

Include:

* Current jobs  
* Vehicle state  
* Vehicle path  
* Field state  
* Storage contents  
* Blocked jobs  
* Last error message

---

7\. Recommended Godot Architecture

7.1 Core Principle

Use Godot scenes for visual/game objects, but keep simulation data in dedicated manager classes and Resources.

Recommended separation:

Visual Nodes \= presentation and interaction

Data Objects \= game state

Managers \= rules and coordination

Resources \= definitions and content data

---

7.2 Scene Tree Proposal

Main.tscn

└── GameRoot (Node3D)

    ├── CameraRig (Node3D)

    │   └── Camera3D

    │

    ├── WorldRoot (Node3D)

    │   ├── TerrainGrid (GridMap)

    │   ├── RoadGrid (GridMap)

    │   ├── FieldRoot (Node3D)

    │   ├── BuildingRoot (Node3D)

    │   ├── VehicleRoot (Node3D)

    │   └── FXRoot (Node3D)

    │

    ├── Systems (Node)

    │   ├── BuildController

    │   ├── SimulationController

    │   ├── LogisticsManager

    │   ├── PathfindingService

    │   ├── VehicleManager

    │   ├── FieldManager

    │   ├── BuildingManager

    │   ├── EconomyManager

    │   └── SaveManager

    │

    └── UI (CanvasLayer)

        ├── TopBar

        ├── BuildMenu

        ├── SelectionPanel

        ├── DebugPanel

        └── Notifications

---

7.3 Autoloads

Use a small number of autoloads.

Recommended:

| Autoload | Purpose |
| ----- | ----- |
| GameDB | Loads static definitions: crops, vehicles, roads, buildings, items |
| EventBus | Global signals for decoupled events |
| Settings | User settings |
| SaveService | Save/load helpers |

Avoid making every manager an autoload. Most managers should live inside `Main.tscn`.

---

7.4 Resources

Use Godot `Resource` classes for content definitions.

Item Definition

class\_name ItemDef

extends Resource

@export var id: StringName

@export var display\_name: String

@export var icon: Texture2D

@export var base\_price: int

Crop Definition

class\_name CropDef

extends Resource

@export var id: StringName

@export var display\_name: String

@export var growth\_time\_seconds: float

@export var input\_item\_id: StringName

@export var input\_amount\_per\_cell: int

@export var output\_item\_id: StringName

@export var output\_amount\_per\_cell: int

Vehicle Definition

class\_name VehicleDef

extends Resource

@export var id: StringName

@export var display\_name: String

@export var speed: float

@export var capacity: int

@export var allowed\_cargo: Array\[StringName\]

@export var scene: PackedScene

Building Definition

class\_name BuildingDef

extends Resource

@export var id: StringName

@export var display\_name: String

@export var footprint: Vector2i

@export var cost: int

@export var scene: PackedScene

@export var storage\_capacity: Dictionary

@export var accepts\_items: Array\[StringName\]

@export var produces\_items: Array\[StringName\]

---

7.5 Suggested Folder Structure

res://

  scenes/

    main/

      Main.tscn

    world/

      TerrainGrid.tscn

    buildings/

      SupplyDepot.tscn

      Silo.tscn

      Market.tscn

      VehicleDepot.tscn

    vehicles/

      SmallTruck.tscn

    ui/

      TopBar.tscn

      BuildMenu.tscn

      SelectionPanel.tscn

  scripts/

    autoload/

      game\_db.gd

      event\_bus.gd

      settings.gd

      save\_service.gd

    systems/

      build\_controller.gd

      simulation\_controller.gd

      logistics\_manager.gd

      pathfinding\_service.gd

      vehicle\_manager.gd

      field\_manager.gd

      building\_manager.gd

      economy\_manager.gd

    data/

      world\_cell.gd

      field\_data.gd

      building\_data.gd

      vehicle\_data.gd

      transport\_job.gd

    resources/

      item\_def.gd

      crop\_def.gd

      vehicle\_def.gd

      building\_def.gd

      road\_def.gd

  data/

    items/

    crops/

    vehicles/

    buildings/

    roads/

  art/

    models/

    materials/

    icons/

    particles/

  docs/

    GDD.md

    ARCHITECTURE.md

    CONTENT\_SCHEMA.md

    AI\_PIPELINE.md

---

8\. Spiral Development Plan

Spiral 0 — Project Foundation

Goal: Create the Godot project foundation.

Deliverables:

* Main scene  
* Camera movement  
* Empty grid map  
* Basic folder structure  
* Basic input handling  
* Debug overlay  
* Placeholder materials

Acceptance criteria:

* Player can pan and zoom camera.  
* Grid is visible.  
* Project runs without errors.

---

Spiral 1 — Grid Construction Prototype

Goal: Build and demolish road cells.

Deliverables:

* WorldGrid  
* Road placement tool  
* Road visual update  
* Cell selection under mouse  
* Basic build validation

Acceptance criteria:

* Player can place roads on the grid.  
* Player can remove roads.  
* Road state is stored in logical grid.  
* Visual road grid matches logical grid.

---

Spiral 2 — Buildings and Fields

Goal: Place buildings and fields.

Deliverables:

* Building placement  
* Field rectangle placement  
* Footprint validation  
* Selection panel  
* Simple building data

Acceptance criteria:

* Player can place Supply Depot, Silo, Market, and Field.  
* Objects cannot overlap.  
* Selected objects show basic info.  
* Buildings can detect adjacent roads.

---

Spiral 3 — Pathfinding

Goal: Vehicles can find road paths.

Deliverables:

* PathfindingService  
* Road graph update  
* Path debug drawing  
* Building road access points

Acceptance criteria:

* System can find path between two connected buildings.  
* System reports no path when disconnected.  
* Debug route can be visualized.

---

Spiral 4 — Vehicle Movement

Goal: One vehicle moves along road paths.

Deliverables:

* Small Truck scene  
* VehicleManager  
* Waypoint movement  
* Rotation toward direction  
* Idle and moving states

Acceptance criteria:

* Vehicle can move from depot to another building.  
* Vehicle follows road cells.  
* Vehicle stops at destination.  
* Movement is smooth enough to be satisfying.

---

Spiral 5 — First Logistics Loop

Goal: Create a complete transport job.

Deliverables:

* TransportJob class  
* LogisticsManager  
* Basic storage  
* Fertilizer delivery from depot to field

Acceptance criteria:

* Field requests fertilizer.  
* Job is created.  
* Vehicle is assigned.  
* Vehicle picks up fertilizer.  
* Vehicle delivers fertilizer.  
* Field state updates.

---

Spiral 6 — Crop Growth and Harvest

Goal: Complete the farming loop.

Deliverables:

* Field growth timer  
* Wheat output  
* Harvest job  
* Delivery to silo  
* Delivery to market  
* Money reward

Acceptance criteria:

* Fertilized field grows.  
* Field becomes harvestable.  
* Wheat is transported to silo.  
* Wheat is sold at market.  
* Player earns money.

---

Spiral 7 — Satisfying Feedback Pass

Goal: Make the loop feel good.

Deliverables:

* Crop growth visuals  
* Vehicle dust particles  
* Loading/unloading animation  
* Storage fill bars  
* Route line when vehicle selected  
* Sound effects  
* Notifications

Acceptance criteria:

* Player can understand what is happening without reading debug text.  
* Watching vehicles work feels pleasant.  
* Field progression is visually obvious.

---

Spiral 8 — Save/Load

Goal: Persist the farm.

Deliverables:

* Save game format  
* Load game format  
* Save/load UI  
* Serialization for grid, buildings, fields, vehicles, storage, money

Acceptance criteria:

* Player can save.  
* Player can load.  
* Farm state is restored correctly.  
* Active jobs can either be restored or safely regenerated.

---

Spiral 9 — Content Expansion Layer

Goal: Add variety without changing core systems.

Possible additions:

* Second crop: corn  
* Second input: seeds  
* Second vehicle: tractor with trailer  
* Second road: gravel road  
* New building: processing mill  
* New product: flour

Acceptance criteria:

* New content is added mostly through Resources.  
* Core systems require minimal changes.  
* Existing MVP loop remains stable.

---

Spiral 10 — Advanced Logistics

Goal: Make the transport network deeper.

Possible additions:

* Vehicle priorities  
* Road speed differences  
* Traffic avoidance  
* Job batching  
* Vehicle compatibility by cargo type  
* Route congestion  
* One-way roads  
* Road upgrades  
* Warehouses with filters

---

Spiral 11 — Advanced Farming

Goal: Add farm management depth.

Possible additions:

* Soil quality  
* Crop rotation  
* Fertilizer types  
* Irrigation  
* Seasons  
* Weather  
* Crop perishability  
* Machinery requirements  
* Worker buildings  
* Maintenance

---

9\. AI-Agent Production Pipeline

9.1 Development Philosophy

The project should be built through small, testable vertical slices.

Each AI agent task should be narrow, explicit, and acceptance-tested.

Bad AI task:

“Make the logistics system.”

Good AI task:

“Create `TransportJob.gd` and a minimal `LogisticsManager.gd` that stores pending jobs, assigns the first pending job to the first idle vehicle, and exposes debug output showing job status.”

---

9.2 Recommended Agent Roles

1\. Game Director Agent

Owns the vision and prevents scope creep.

Responsibilities:

* Maintain GDD  
* Approve feature scope  
* Keep MVP small  
* Decide what is postponed

2\. Architecture Agent

Owns technical structure.

Responsibilities:

* Maintain `ARCHITECTURE.md`  
* Define folder structure  
* Define data model  
* Review coupling between systems  
* Prevent large rewrites

3\. Gameplay Code Agent

Implements gameplay systems.

Responsibilities:

* Grid  
* Construction  
* Fields  
* Vehicles  
* Logistics  
* Economy

4\. UI Agent

Implements menus and panels.

Responsibilities:

* Build menu  
* Selection panel  
* Debug panel  
* Notifications  
* Resource counters

5\. Art Placeholder Agent

Creates simple placeholder assets.

Responsibilities:

* Low-poly road tiles  
* Simple field meshes  
* Building blockouts  
* Vehicle blockout  
* Icons

6\. QA Agent

Tests each spiral.

Responsibilities:

* Manual test checklists  
* Bug reports  
* Regression tests  
* Edge cases  
* Pathfinding failure cases

7\. Documentation Agent

Keeps project docs updated.

Responsibilities:

* Update GDD  
* Update architecture notes  
* Update content schemas  
* Update AI task history

---

9.3 Task Ticket Template for AI Agents

Each task should use this format:

\# Task: \[Short Name\]

\#\# Goal

Describe the specific result.

\#\# Context

Explain the relevant systems and files.

\#\# Files to Create or Modify

\- \`res://scripts/...\`

\- \`res://scenes/...\`

\#\# Constraints

\- Use GDScript.

\- Keep logic data-driven where possible.

\- Do not rewrite unrelated systems.

\- Keep MVP scope.

\- Add debug visibility.

\#\# Required Behavior

List exact behavior.

\#\# Acceptance Criteria

\- \[ \] Criterion 1

\- \[ \] Criterion 2

\- \[ \] Criterion 3

\#\# Manual Test Steps

1\. Start game.

2\. Do action.

3\. Expected result.

\#\# Notes

Any additional implementation notes.

---

9.4 AI Iteration Rules

To keep AI development stable:

1. One task per agent per iteration.  
2. Avoid broad refactors during feature implementation.  
3. Always update documentation when changing architecture.  
4. Always include manual test steps.  
5. Use placeholder assets first.  
6. Prioritize visible behavior over hidden complexity.  
7. Keep all systems debuggable.  
8. Prefer data-driven Resources for new content.  
9. Do not add new gameplay complexity until the current loop works.  
10. If something becomes hard to test, simplify it.

---

10\. First 20 Implementation Tasks

Task 1 — Create Project Structure

Create folders, main scene, empty systems, and documentation files.

Task 2 — Camera Controller

Implement pan and zoom for top-down 3D camera.

Task 3 — Logical World Grid

Create `WorldGrid` and `WorldCell`.

Task 4 — Mouse Cell Picking

Convert mouse position to grid cell.

Task 5 — Road Placement

Allow placing and removing road cells.

Task 6 — Road Visuals

Display roads using GridMap or instanced placeholder meshes.

Task 7 — Building Definitions

Create Resource classes for buildings.

Task 8 — Building Placement

Allow placing Supply Depot, Silo, Market, and Vehicle Depot.

Task 9 — Field Placement

Allow dragging a rectangle to create a wheat field.

Task 10 — Selection System

Click object and show basic data in UI.

Task 11 — Pathfinding Service

Create pathfinding over road cells.

Task 12 — Path Debug View

Draw path preview between two selected points.

Task 13 — Vehicle Scene

Create placeholder truck with movement script.

Task 14 — Vehicle Manager

Spawn one truck at Vehicle Depot.

Task 15 — Transport Job Data

Create `TransportJob` class and job list.

Task 16 — Logistics Manager

Assign first pending job to first idle vehicle.

Task 17 — Fertilizer Delivery

Create field fertilizer request and delivery job.

Task 18 — Field Growth

Start growth after fertilizer delivery.

Task 19 — Wheat Harvest Delivery

Move wheat from field to silo.

Task 20 — Market Sale

Move wheat from silo to market and reward money.

---

11\. Content Expansion Roadmap

11.1 Crops

MVP:

* Wheat

Next:

* Corn  
* Potatoes  
* Soybeans  
* Tomatoes

Later:

* Fruit trees  
* Greenhouse crops  
* Region-specific crops  
* Perennial crops  
* Multi-harvest crops

---

11.2 Inputs

MVP:

* Fertilizer

Next:

* Seeds  
* Water

Later:

* Pesticide  
* Compost  
* Animal manure  
* Fuel  
* Packaging

---

11.3 Vehicles

MVP:

* Small Farm Truck

Next:

* Tractor with trailer  
* Harvester

Later:

* Forklift  
* Tanker truck  
* Refrigerated truck  
* Electric cart  
* Heavy cargo truck  
* Autonomous drone cart

---

11.4 Roads

MVP:

* Dirt Road

Next:

* Gravel Road  
* Asphalt Road

Later:

* One-way road  
* Service road  
* Bridge  
* Gate  
* Loading bay  
* Parking area  
* Priority lane

---

11.5 Buildings

MVP:

* Supply Depot  
* Vehicle Depot  
* Silo  
* Market

Next:

* Warehouse  
* Mill  
* Garage  
* Fuel tank

Later:

* Dairy  
* Bakery  
* Cannery  
* Composting facility  
* Cold storage  
* Train station  
* Port  
* Export terminal

---

12\. “Oddly Satisfying” Feature List

Add these early when possible:

Visual

* Smooth vehicle curves at corners  
* Dust puffs on dirt roads  
* Crop rows changing color as they grow  
* Small loading progress ring  
* Tiny cargo icons above vehicles  
* Storage bars filling up  
* Route highlights  
* Fields swaying subtly

Audio

* Soft construction click  
* Vehicle engine hum  
* Loading beep  
* Delivery chime  
* Harvest rustle  
* Money tick sound

UI Feedback

* Clear task completion popups  
* “No road connection” warning  
* “Vehicle assigned” indicator  
* “Field ready” notification  
* Hover outlines

Systemic Satisfaction

* Vehicles automatically choose jobs  
* Roads immediately become useful  
* Better layout visibly reduces travel time  
* Storage fills and empties visibly  
* The farm gradually becomes a moving machine

---

13\. Technical Risks and Mitigations

Risk: Scope Creep

Mitigation:

* Keep MVP to one crop, one vehicle, one road.  
* Any new feature must fit the spiral roadmap.

Risk: Pathfinding Complexity

Mitigation:

* Use road-only grid pathfinding.  
* Disable traffic collision in MVP.  
* Add congestion later.

Risk: Godot Scene Coupling

Mitigation:

* Keep gameplay state outside visual nodes.  
* Use manager classes and Resources.  
* Use signals for events.

Risk: AI Agents Creating Inconsistent Code

Mitigation:

* Maintain architecture docs.  
* Use small task tickets.  
* Require acceptance criteria.  
* Require test steps.  
* Avoid large multi-system tasks.

Risk: Simulation Becomes Invisible

Mitigation:

* Add debug panels early.  
* Add route drawing.  
* Add object state panels.  
* Make all jobs visible.

---

14\. MVP Success Criteria

The MVP is successful when:

* The player can build a small road network.  
* The player can place a field and basic buildings.  
* A vehicle can move along player-built roads.  
* A field can request input.  
* A vehicle can deliver input.  
* The field can grow and produce wheat.  
* Wheat can be transported to storage.  
* Wheat can be sold for money.  
* The player can understand the loop visually.  
* Watching the vehicle system is satisfying enough to justify expanding the project.

---

15\. Final MVP Vision

The first playable version should feel like a tiny living farm machine.

It does not need many crops, buildings, or vehicles.

It only needs one complete loop:

A field needs fertilizer.  
A truck drives through roads the player built.  
The field grows.  
Wheat is harvested.  
The truck carries wheat to storage.  
Another delivery sells the wheat.  
The player earns money and expands.

Once this loop feels good, the game can grow outward in spirals.

g Title: Farmline Logistics  
1\. High Concept

**Farmline Logistics** is a top-down 3D farm logistics management game inspired by the intersection of agricultural planning and transport network optimization.

The player builds fields, roads, depots, warehouses, and production buildings on a grid-based map. Crops require inputs, grow over time, are harvested, stored, transported, and sold. The core satisfaction comes from watching vehicles smoothly move through the road network the player designed, carrying goods between buildings and fields.

The game should feel:

* Calm  
* Readable  
* Modular  
* Visually satisfying  
* Systemic but not overwhelming  
* Easy to expand through new crops, vehicles, buildings, roads, and production chains

The first goal is not to build a full farming simulator. The first goal is to build a small but functional logistics loop that can later grow in complexity.

---

2\. Design Pillars

2.1 Build the Network

The player creates a farm layout using roads, fields, and buildings. Roads are not decorative: they define the logistics network.

The first major player question is:

“How do I arrange my farm so vehicles can move efficiently?”

2.2 Watch the Flow

Vehicles should be pleasant to watch. Even if the simulation is simple, the player should feel satisfaction from seeing trucks, tractors, or small utility vehicles moving along roads, picking up inputs, delivering goods, and returning to depots.

The game should prioritize visual feedback:

* Vehicles visibly carrying cargo  
* Smooth turning  
* Small dust trails  
* Storage fill bars  
* Field growth stages  
* Clear route lines  
* Pleasant construction sounds  
* Subtle animations on buildings and fields

2.3 Simple Rules, Expandable Systems

The MVP should use a small number of content types:

* 1 crop  
* 1 road type  
* 1 vehicle type  
* 3 or 4 buildings  
* 1 basic production chain

The architecture should support future expansion without rewriting the core systems.

2.4 Logistics First, Farming Second

The game is not initially about realistic agronomy. Farming is the source of production, but logistics is the main toy.

The core loop is:

Build → Produce → Request Transport → Vehicle Moves → Storage Updates → Sell/Process → Improve Layout

---

3\. Target Experience

Genre

Top-down 3D management / logistics / farming sim.

Camera

Fixed or semi-fixed top-down 3D camera with:

* Pan  
* Zoom  
* Optional rotation later  
* Clear grid-based placement

Visual Style

Simple low-poly or stylized 3D.

Recommended direction:

* Clean terrain  
* Soft colors  
* Modular roads  
* Fields with visible crop rows  
* Buildings with simple silhouettes  
* Vehicles with exaggerated readability  
* Minimal realism  
* Strong visual clarity

Player Fantasy

The player is not manually driving vehicles. The player is designing a farm-logistics machine.

The pleasure should come from building a system and watching it work.

---

4\. Core Gameplay Loop

4.1 MVP Loop

1. Player places a field.  
2. Player places a supply depot.  
3. Player places a silo or warehouse.  
4. Player places a market/export point.  
5. Player connects everything with roads.  
6. Player selects a crop for the field.  
7. The field requests inputs.  
8. A vehicle takes the input from the depot to the field.  
9. The field grows over time.  
10. The field becomes ready to harvest.  
11. A vehicle transports harvested goods to the silo.  
12. A vehicle transports goods from the silo to the market.  
13. Player earns money.  
14. Player expands the farm.

4.2 MVP Resources

For the first playable version:

| Resource | Type | Purpose |
| ----- | ----- | ----- |
| Fertilizer | Input | Delivered from Supply Depot to Field |
| Wheat | Crop Output | Produced by Field |
| Money | Abstract Currency | Earned by selling Wheat |

Optional simplification:

* Seeds are assumed and do not need transport in MVP.  
* Water is ignored in MVP.  
* Fuel is ignored in MVP.

4.3 MVP Buildings

| Building | Role |
| ----- | ----- |
| Supply Depot | Provides fertilizer |
| Field | Produces wheat after receiving input |
| Silo | Stores wheat |
| Market / Export Point | Consumes wheat and gives money |
| Vehicle Depot | Spawns and stores vehicles |

For an even smaller prototype, Supply Depot and Vehicle Depot can be merged into one “Farm Depot”.

4.4 MVP Vehicles

Only one vehicle type:

| Vehicle | Role |
| ----- | ----- |
| Small Farm Truck | Moves fertilizer and wheat along roads |

Vehicle behavior:

* Has cargo capacity  
* Has current task  
* Has origin and destination  
* Uses road pathfinding  
* Moves visually along cell-center waypoints  
* Loads and unloads instantly in MVP

---

5\. Scope Definition

5.1 MVP Included

The MVP should include:

* Grid-based map  
* Basic terrain  
* Road placement  
* Building placement  
* Field placement  
* One crop: wheat  
* One input: fertilizer  
* One output: wheat  
* One vehicle type  
* Basic road pathfinding  
* Vehicle task assignment  
* Simple field growth timer  
* Basic storage quantities  
* Basic money system  
* Basic UI for build tools and resource counters  
* Save/load if possible, but not mandatory for first internal prototype

5.2 MVP Excluded

The MVP should not include:

* Seasons  
* Weather  
* Soil chemistry  
* Crop rotation  
* Multiple crop types  
* Multiple road types  
* Multiple vehicle types  
* Vehicle collision avoidance  
* Traffic signals  
* Workers  
* Animal husbandry  
* Multiplayer  
* Procedural maps  
* Advanced economy  
* Contracts  
* Detailed maintenance  
* Fuel simulation  
* Complex production chains  
* Mod support

These can be added later in spiral development.

---

6\. Core Systems

6.1 World Grid System

The game should use a logical 2D grid even though the visuals are 3D.

Each cell is addressed by `Vector2i`.

Example:

Vector2i(10, 4\)

Each grid cell can contain:

* Terrain type  
* Road type  
* Field reference  
* Building reference  
* Occupancy state  
* Build permissions  
* Pathfinding cost

Recommended approach:

* Use a custom `WorldGrid` data model for gameplay logic.  
* Use Godot `GridMap` or instanced scenes for visual representation.  
* Do not rely on the visual scene tree as the source of truth.

The logical grid should be authoritative.

Example Cell Data  
class\_name WorldCell

var terrain\_type: StringName \= &"grass"  
var road\_id: StringName \= &""  
var field\_id: int \= \-1  
var building\_id: int \= \-1  
var is\_buildable: bool \= true  
var is\_road: bool \= false  
var path\_cost: float \= 1.0

---

6.2 Construction System

The construction system should allow the player to place:

* Roads  
* Fields  
* Buildings

Build Modes

Recommended MVP build modes:

| Mode | Description |
| ----- | ----- |
| Road Tool | Click and drag to place road cells |
| Field Tool | Drag rectangle to create field |
| Building Tool | Place selected building on valid cells |
| Demolish Tool | Remove roads/buildings/fields |

Placement Rules

Basic rules:

* Roads can be placed on empty terrain.  
* Buildings require a rectangular footprint.  
* Fields require a rectangular footprint.  
* Buildings must not overlap other buildings or fields.  
* Fields must not overlap buildings.  
* Vehicles can only drive on road cells.  
* Buildings must connect to at least one adjacent road cell.

Future Rules

Later, construction can support:

* Road upgrade  
* Road type selection  
* Curved visual roads  
* Bridges  
* Gates  
* Decorative objects  
* Terrain restrictions  
* Cost by terrain type

---

6.3 Field System

Fields are rectangular groups of cells controlled as one entity.

Field States

MVP field lifecycle:

Empty → WaitingForInput → Growing → ReadyToHarvest → Harvested

Field Data  
class\_name FieldData

var id: int  
var cells: Array\[Vector2i\]  
var crop\_id: StringName \= &"wheat"  
var state: StringName \= &"empty"  
var growth\_progress: float \= 0.0  
var required\_fertilizer: int \= 10  
var current\_fertilizer: int \= 0  
var expected\_yield: int \= 30

MVP Behavior

* When crop is selected, field requests fertilizer.  
* Logistics system creates a delivery task.  
* When fertilizer is delivered, the field starts growing.  
* Growth progresses over time.  
* When growth reaches 100%, field requests harvest transport.  
* Harvested wheat is transported to silo.

Future Expansion

Later field complexity may include:

* Soil quality  
* pH  
* Nitrogen  
* Moisture  
* Crop rotation  
* Seasons  
* Weeds  
* Pests  
* Disease  
* Irrigation  
* Machinery requirements  
* Harvest windows  
* Crop perishability

---

6.4 Logistics System

The logistics system is the heart of the game.

It converts production needs into transport jobs.

MVP Transport Job

A transport job contains:

class\_name TransportJob

var id: int  
var cargo\_id: StringName  
var amount: int  
var pickup\_entity\_id: int  
var dropoff\_entity\_id: int  
var status: StringName \= &"pending"  
var assigned\_vehicle\_id: int \= \-1

Job Types

MVP:

* Deliver fertilizer from Supply Depot to Field  
* Deliver wheat from Field to Silo  
* Deliver wheat from Silo to Market

Future:

* Deliver seeds  
* Deliver fuel  
* Deliver water  
* Deliver animal feed  
* Move processed goods  
* Move intermediate goods  
* Support contracts  
* Support priority levels

Job Flow  
Need Detected  
→ Job Created  
→ Vehicle Assigned  
→ Vehicle Path Requested  
→ Vehicle Moves to Pickup  
→ Load Cargo  
→ Vehicle Moves to Dropoff  
→ Unload Cargo  
→ Job Completed

Job Assignment Strategy

MVP strategy:

* Find first idle vehicle.  
* Assign first pending job.  
* Calculate path.  
* Execute.

Later strategy:

* Nearest available vehicle  
* Priority queue  
* Vehicle cargo compatibility  
* Route efficiency  
* Depot balancing  
* Job batching  
* Multi-stop orders

---

6.5 Vehicle System

Vehicles are visual agents that execute transport jobs.

MVP Vehicle States  
Idle  
MovingToPickup  
Loading  
MovingToDropoff  
Unloading  
ReturningToDepot

Vehicle Data  
class\_name VehicleData

var id: int  
var vehicle\_type\_id: StringName \= &"small\_truck"  
var current\_cell: Vector2i  
var path: Array\[Vector2i\] \= \[\]  
var speed: float \= 4.0  
var capacity: int \= 20  
var cargo\_id: StringName \= &""  
var cargo\_amount: int \= 0  
var job\_id: int \= \-1

Movement

Recommended MVP movement:

* Pathfinding returns a list of grid cells.  
* Convert each cell to a 3D world position.  
* Vehicle moves smoothly from waypoint to waypoint.  
* Vehicle rotates toward movement direction.  
* Vehicle does not collide with other vehicles in MVP.

Visual Satisfaction

Add early:

* Smooth acceleration/deceleration  
* Slight bobbing or suspension movement  
* Dust particles on roads  
* Cargo visual indicator  
* Small loading/unloading animation  
* Route preview line when selected  
* Sound effects for loading and delivery

---

6.6 Pathfinding System

For MVP, use grid-based pathfinding rather than full 3D navigation.

Recommended logic:

* Roads are walkable/drivable cells.  
* Non-road cells are blocked.  
* A building is connected through adjacent road cells.  
* Vehicles path from road access point to road access point.  
* Use `AStarGrid2D` or a custom A\* wrapper.

Why Grid Pathfinding?

Because the game is grid-based and road-based. The road network is the gameplay object. A grid path is easier to debug, easier to save, and easier for AI agents to reason about.

MVP Path Rules

* Vehicles only move on road cells.  
* Diagonal movement disabled at first.  
* Roads have equal cost.  
* Recalculate path when a job is assigned.  
* If no path exists, job is marked blocked.

Future Pathfinding

Later additions:

* Different road speeds  
* Dirt road vs gravel vs asphalt  
* One-way roads  
* Bridges  
* Traffic congestion  
* Vehicle avoidance  
* Intersections  
* Traffic lights  
* Time-expanded reservation system  
* Tractors moving inside fields along row paths

---

6.7 Economy System

MVP economy should be intentionally simple.

MVP Rules

* Player starts with money.  
* Roads, fields, buildings, and vehicles cost money.  
* Selling wheat gives money.  
* No loans.  
* No market fluctuation.  
* No maintenance.  
* No wages.

Example MVP Prices

| Item | Value |
| ----- | ----- |
| Starting Money | 10,000 |
| Road Cell | 10 |
| Field Cell | 20 |
| Supply Depot | 500 |
| Silo | 700 |
| Market | Free / prebuilt |
| Small Truck | 1,000 |
| Wheat Sale Price | 5 per unit |

These values are placeholders and should be balanced after the loop feels good.

---

6.8 User Interface

MVP UI should be minimal.

Required UI

* Money counter  
* Fertilizer amount  
* Wheat amount  
* Build menu  
* Selected object panel  
* Vehicle status panel  
* Field status panel  
* Job list debug panel

Debug UI Is Important

Because the project will be developed with AI agents, debug visibility is essential.

Include:

* Current jobs  
* Vehicle state  
* Vehicle path  
* Field state  
* Storage contents  
* Blocked jobs  
* Last error message

---

7\. Recommended Godot Architecture

7.1 Core Principle

Use Godot scenes for visual/game objects, but keep simulation data in dedicated manager classes and Resources.

Recommended separation:

Visual Nodes \= presentation and interaction  
Data Objects \= game state  
Managers \= rules and coordination  
Resources \= definitions and content data

---

7.2 Scene Tree Proposal

Main.tscn  
└── GameRoot (Node3D)  
    ├── CameraRig (Node3D)  
    │   └── Camera3D  
    │  
    ├── WorldRoot (Node3D)  
    │   ├── TerrainGrid (GridMap)  
    │   ├── RoadGrid (GridMap)  
    │   ├── FieldRoot (Node3D)  
    │   ├── BuildingRoot (Node3D)  
    │   ├── VehicleRoot (Node3D)  
    │   └── FXRoot (Node3D)  
    │  
    ├── Systems (Node)  
    │   ├── BuildController  
    │   ├── SimulationController  
    │   ├── LogisticsManager  
    │   ├── PathfindingService  
    │   ├── VehicleManager  
    │   ├── FieldManager  
    │   ├── BuildingManager  
    │   ├── EconomyManager  
    │   └── SaveManager  
    │  
    └── UI (CanvasLayer)  
        ├── TopBar  
        ├── BuildMenu  
        ├── SelectionPanel  
        ├── DebugPanel  
        └── Notifications

---

7.3 Autoloads

Use a small number of autoloads.

Recommended:

| Autoload | Purpose |
| ----- | ----- |
| `GameDB` | Loads static definitions: crops, vehicles, roads, buildings, items |
| `EventBus` | Global signals for decoupled events |
| `Settings` | User settings |
| `SaveService` | Save/load helpers |

Avoid making every manager an autoload. Most managers should live inside `Main.tscn`.

---

7.4 Resources

Use Godot `Resource` classes for content definitions.

Item Definition  
class\_name ItemDef  
extends Resource

@export var id: StringName  
@export var display\_name: String  
@export var icon: Texture2D  
@export var base\_price: int

Crop Definition  
class\_name CropDef  
extends Resource

@export var id: StringName  
@export var display\_name: String  
@export var growth\_time\_seconds: float  
@export var input\_item\_id: StringName  
@export var input\_amount\_per\_cell: int  
@export var output\_item\_id: StringName  
@export var output\_amount\_per\_cell: int

Vehicle Definition  
class\_name VehicleDef  
extends Resource

@export var id: StringName  
@export var display\_name: String  
@export var speed: float  
@export var capacity: int  
@export var allowed\_cargo: Array\[StringName\]  
@export var scene: PackedScene

Building Definition  
class\_name BuildingDef  
extends Resource

@export var id: StringName  
@export var display\_name: String  
@export var footprint: Vector2i  
@export var cost: int  
@export var scene: PackedScene  
@export var storage\_capacity: Dictionary  
@export var accepts\_items: Array\[StringName\]  
@export var produces\_items: Array\[StringName\]

---

7.5 Suggested Folder Structure

res://  
  scenes/  
    main/  
      Main.tscn  
    world/  
      TerrainGrid.tscn  
    buildings/  
      SupplyDepot.tscn  
      Silo.tscn  
      Market.tscn  
      VehicleDepot.tscn  
    vehicles/  
      SmallTruck.tscn  
    ui/  
      TopBar.tscn  
      BuildMenu.tscn  
      SelectionPanel.tscn

  scripts/  
    autoload/  
      game\_db.gd  
      event\_bus.gd  
      settings.gd  
      save\_service.gd  
    systems/  
      build\_controller.gd  
      simulation\_controller.gd  
      logistics\_manager.gd  
      pathfinding\_service.gd  
      vehicle\_manager.gd  
      field\_manager.gd  
      building\_manager.gd  
      economy\_manager.gd  
    data/  
      world\_cell.gd  
      field\_data.gd  
      building\_data.gd  
      vehicle\_data.gd  
      transport\_job.gd  
    resources/  
      item\_def.gd  
      crop\_def.gd  
      vehicle\_def.gd  
      building\_def.gd  
      road\_def.gd

  data/  
    items/  
    crops/  
    vehicles/  
    buildings/  
    roads/

  art/  
    models/  
    materials/  
    icons/  
    particles/

  docs/  
    GDD.md  
    ARCHITECTURE.md  
    CONTENT\_SCHEMA.md  
    AI\_PIPELINE.md

---

8\. Spiral Development Plan

Spiral 0 — Project Foundation

Goal: Create the Godot project foundation.

Deliverables:

* Main scene  
* Camera movement  
* Empty grid map  
* Basic folder structure  
* Basic input handling  
* Debug overlay  
* Placeholder materials

Acceptance criteria:

* Player can pan and zoom camera.  
* Grid is visible.  
* Project runs without errors.

---

Spiral 1 — Grid Construction Prototype

Goal: Build and demolish road cells.

Deliverables:

* `WorldGrid`  
* Road placement tool  
* Road visual update  
* Cell selection under mouse  
* Basic build validation

Acceptance criteria:

* Player can place roads on the grid.  
* Player can remove roads.  
* Road state is stored in logical grid.  
* Visual road grid matches logical grid.

---

Spiral 2 — Buildings and Fields

Goal: Place buildings and fields.

Deliverables:

* Building placement  
* Field rectangle placement  
* Footprint validation  
* Selection panel  
* Simple building data

Acceptance criteria:

* Player can place Supply Depot, Silo, Market, and Field.  
* Objects cannot overlap.  
* Selected objects show basic info.  
* Buildings can detect adjacent roads.

---

Spiral 3 — Pathfinding

Goal: Vehicles can find road paths.

Deliverables:

* `PathfindingService`  
* Road graph update  
* Path debug drawing  
* Building road access points

Acceptance criteria:

* System can find path between two connected buildings.  
* System reports no path when disconnected.  
* Debug route can be visualized.

---

Spiral 4 — Vehicle Movement

Goal: One vehicle moves along road paths.

Deliverables:

* Small Truck scene  
* VehicleManager  
* Waypoint movement  
* Rotation toward direction  
* Idle and moving states

Acceptance criteria:

* Vehicle can move from depot to another building.  
* Vehicle follows road cells.  
* Vehicle stops at destination.  
* Movement is smooth enough to be satisfying.

---

Spiral 5 — First Logistics Loop

Goal: Create a complete transport job.

Deliverables:

* TransportJob class  
* LogisticsManager  
* Basic storage  
* Fertilizer delivery from depot to field

Acceptance criteria:

* Field requests fertilizer.  
* Job is created.  
* Vehicle is assigned.  
* Vehicle picks up fertilizer.  
* Vehicle delivers fertilizer.  
* Field state updates.

---

Spiral 6 — Crop Growth and Harvest

Goal: Complete the farming loop.

Deliverables:

* Field growth timer  
* Wheat output  
* Harvest job  
* Delivery to silo  
* Delivery to market  
* Money reward

Acceptance criteria:

* Fertilized field grows.  
* Field becomes harvestable.  
* Wheat is transported to silo.  
* Wheat is sold at market.  
* Player earns money.

---

Spiral 7 — Satisfying Feedback Pass

Goal: Make the loop feel good.

Deliverables:

* Crop growth visuals  
* Vehicle dust particles  
* Loading/unloading animation  
* Storage fill bars  
* Route line when vehicle selected  
* Sound effects  
* Notifications

Acceptance criteria:

* Player can understand what is happening without reading debug text.  
* Watching vehicles work feels pleasant.  
* Field progression is visually obvious.

---

Spiral 8 — Save/Load

Goal: Persist the farm.

Deliverables:

* Save game format  
* Load game format  
* Save/load UI  
* Serialization for grid, buildings, fields, vehicles, storage, money

Acceptance criteria:

* Player can save.  
* Player can load.  
* Farm state is restored correctly.  
* Active jobs can either be restored or safely regenerated.

---

Spiral 9 — Content Expansion Layer

Goal: Add variety without changing core systems.

Possible additions:

* Second crop: corn  
* Second input: seeds  
* Second vehicle: tractor with trailer  
* Second road: gravel road  
* New building: processing mill  
* New product: flour

Acceptance criteria:

* New content is added mostly through Resources.  
* Core systems require minimal changes.  
* Existing MVP loop remains stable.

---

Spiral 10 — Advanced Logistics

Goal: Make the transport network deeper.

Possible additions:

* Vehicle priorities  
* Road speed differences  
* Traffic avoidance  
* Job batching  
* Vehicle compatibility by cargo type  
* Route congestion  
* One-way roads  
* Road upgrades  
* Warehouses with filters

---

Spiral 11 — Advanced Farming

Goal: Add farm management depth.

Possible additions:

* Soil quality  
* Crop rotation  
* Fertilizer types  
* Irrigation  
* Seasons  
* Weather  
* Crop perishability  
* Machinery requirements  
* Worker buildings  
* Maintenance

---

9\. AI-Agent Production Pipeline

9.1 Development Philosophy

The project should be built through small, testable vertical slices.

Each AI agent task should be narrow, explicit, and acceptance-tested.

Bad AI task:

“Make the logistics system.”

Good AI task:

“Create `TransportJob.gd` and a minimal `LogisticsManager.gd` that stores pending jobs, assigns the first pending job to the first idle vehicle, and exposes debug output showing job status.”

---

9.2 Recommended Agent Roles

1\. Game Director Agent

Owns the vision and prevents scope creep.

Responsibilities:

* Maintain GDD  
* Approve feature scope  
* Keep MVP small  
* Decide what is postponed

2\. Architecture Agent

Owns technical structure.

Responsibilities:

* Maintain `ARCHITECTURE.md`  
* Define folder structure  
* Define data model  
* Review coupling between systems  
* Prevent large rewrites

3\. Gameplay Code Agent

Implements gameplay systems.

Responsibilities:

* Grid  
* Construction  
* Fields  
* Vehicles  
* Logistics  
* Economy

4\. UI Agent

Implements menus and panels.

Responsibilities:

* Build menu  
* Selection panel  
* Debug panel  
* Notifications  
* Resource counters

5\. Art Placeholder Agent

Creates simple placeholder assets.

Responsibilities:

* Low-poly road tiles  
* Simple field meshes  
* Building blockouts  
* Vehicle blockout  
* Icons

6\. QA Agent

Tests each spiral.

Responsibilities:

* Manual test checklists  
* Bug reports  
* Regression tests  
* Edge cases  
* Pathfinding failure cases

7\. Documentation Agent

Keeps project docs updated.

Responsibilities:

* Update GDD  
* Update architecture notes  
* Update content schemas  
* Update AI task history

---

9.3 Task Ticket Template for AI Agents

Each task should use this format:

\# Task: \[Short Name\]

\#\# Goal

Describe the specific result.

\#\# Context

Explain the relevant systems and files.

\#\# Files to Create or Modify

\- \`res://scripts/...\`  
\- \`res://scenes/...\`

\#\# Constraints

\- Use GDScript.  
\- Keep logic data-driven where possible.  
\- Do not rewrite unrelated systems.  
\- Keep MVP scope.  
\- Add debug visibility.

\#\# Required Behavior

List exact behavior.

\#\# Acceptance Criteria

\- \[ \] Criterion 1  
\- \[ \] Criterion 2  
\- \[ \] Criterion 3

\#\# Manual Test Steps

1\. Start game.  
2\. Do action.  
3\. Expected result.

\#\# Notes

Any additional implementation notes.

---

9.4 AI Iteration Rules

To keep AI development stable:

1. One task per agent per iteration.  
2. Avoid broad refactors during feature implementation.  
3. Always update documentation when changing architecture.  
4. Always include manual test steps.  
5. Use placeholder assets first.  
6. Prioritize visible behavior over hidden complexity.  
7. Keep all systems debuggable.  
8. Prefer data-driven Resources for new content.  
9. Do not add new gameplay complexity until the current loop works.  
10. If something becomes hard to test, simplify it.

---

10\. First 20 Implementation Tasks

Task 1 — Create Project Structure

Create folders, main scene, empty systems, and documentation files.

Task 2 — Camera Controller

Implement pan and zoom for top-down 3D camera.

Task 3 — Logical World Grid

Create `WorldGrid` and `WorldCell`.

Task 4 — Mouse Cell Picking

Convert mouse position to grid cell.

Task 5 — Road Placement

Allow placing and removing road cells.

Task 6 — Road Visuals

Display roads using GridMap or instanced placeholder meshes.

Task 7 — Building Definitions

Create Resource classes for buildings.

Task 8 — Building Placement

Allow placing Supply Depot, Silo, Market, and Vehicle Depot.

Task 9 — Field Placement

Allow dragging a rectangle to create a wheat field.

Task 10 — Selection System

Click object and show basic data in UI.

Task 11 — Pathfinding Service

Create pathfinding over road cells.

Task 12 — Path Debug View

Draw path preview between two selected points.

Task 13 — Vehicle Scene

Create placeholder truck with movement script.

Task 14 — Vehicle Manager

Spawn one truck at Vehicle Depot.

Task 15 — Transport Job Data

Create `TransportJob` class and job list.

Task 16 — Logistics Manager

Assign first pending job to first idle vehicle.

Task 17 — Fertilizer Delivery

Create field fertilizer request and delivery job.

Task 18 — Field Growth

Start growth after fertilizer delivery.

Task 19 — Wheat Harvest Delivery

Move wheat from field to silo.

Task 20 — Market Sale

Move wheat from silo to market and reward money.

---

11\. Content Expansion Roadmap

11.1 Crops

MVP:

* Wheat

Next:

* Corn  
* Potatoes  
* Soybeans  
* Tomatoes

Later:

* Fruit trees  
* Greenhouse crops  
* Region-specific crops  
* Perennial crops  
* Multi-harvest crops

---

11.2 Inputs

MVP:

* Fertilizer

Next:

* Seeds  
* Water

Later:

* Pesticide  
* Compost  
* Animal manure  
* Fuel  
* Packaging

---

11.3 Vehicles

MVP:

* Small Farm Truck

Next:

* Tractor with trailer  
* Harvester

Later:

* Forklift  
* Tanker truck  
* Refrigerated truck  
* Electric cart  
* Heavy cargo truck  
* Autonomous drone cart

---

11.4 Roads

MVP:

* Dirt Road

Next:

* Gravel Road  
* Asphalt Road

Later:

* One-way road  
* Service road  
* Bridge  
* Gate  
* Loading bay  
* Parking area  
* Priority lane

---

11.5 Buildings

MVP:

* Supply Depot  
* Vehicle Depot  
* Silo  
* Market

Next:

* Warehouse  
* Mill  
* Garage  
* Fuel tank

Later:

* Dairy  
* Bakery  
* Cannery  
* Composting facility  
* Cold storage  
* Train station  
* Port  
* Export terminal

---

12\. “Oddly Satisfying” Feature List

Add these early when possible:

Visual

* Smooth vehicle curves at corners  
* Dust puffs on dirt roads  
* Crop rows changing color as they grow  
* Small loading progress ring  
* Tiny cargo icons above vehicles  
* Storage bars filling up  
* Route highlights  
* Fields swaying subtly

Audio

* Soft construction click  
* Vehicle engine hum  
* Loading beep  
* Delivery chime  
* Harvest rustle  
* Money tick sound

UI Feedback

* Clear task completion popups  
* “No road connection” warning  
* “Vehicle assigned” indicator  
* “Field ready” notification  
* Hover outlines

Systemic Satisfaction

* Vehicles automatically choose jobs  
* Roads immediately become useful  
* Better layout visibly reduces travel time  
* Storage fills and empties visibly  
* The farm gradually becomes a moving machine

---

13\. Technical Risks and Mitigations

Risk: Scope Creep

Mitigation:

* Keep MVP to one crop, one vehicle, one road.  
* Any new feature must fit the spiral roadmap.

Risk: Pathfinding Complexity

Mitigation:

* Use road-only grid pathfinding.  
* Disable traffic collision in MVP.  
* Add congestion later.

Risk: Godot Scene Coupling

Mitigation:

* Keep gameplay state outside visual nodes.  
* Use manager classes and Resources.  
* Use signals for events.

Risk: AI Agents Creating Inconsistent Code

Mitigation:

* Maintain architecture docs.  
* Use small task tickets.  
* Require acceptance criteria.  
* Require test steps.  
* Avoid large multi-system tasks.

Risk: Simulation Becomes Invisible

Mitigation:

* Add debug panels early.  
* Add route drawing.  
* Add object state panels.  
* Make all jobs visible.

---

14\. MVP Success Criteria

The MVP is successful when:

* The player can build a small road network.  
* The player can place a field and basic buildings.  
* A vehicle can move along player-built roads.  
* A field can request input.  
* A vehicle can deliver input.  
* The field can grow and produce wheat.  
* Wheat can be transported to storage.  
* Wheat can be sold for money.  
* The player can understand the loop visually.  
* Watching the vehicle system is satisfying enough to justify expanding the project.

---

15\. Final MVP Vision

The first playable version should feel like a tiny living farm machine.

It does not need many crops, buildings, or vehicles.

It only needs one complete loop:

A field needs fertilizer.  
A truck drives through roads the player built.  
The field grows.  
Wheat is harvested.  
The truck carries wheat to storage.  
Another delivery sells the wheat.  
The player earns money and expands.

Once this loop feels good, the game can grow outward in spirals.

