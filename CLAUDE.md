# Farmline Logistics — Arquitetura e Guardrails

Simulador de logistica agricola top-down 3D em **Godot 4.3** (GDScript).
A sequencia de passos do MVP esta em `docs/MVP_PLAN.md`. Este arquivo define
as decisoes de arquitetura que valem para todos os passos.

## Principios

1. **A grade logica e autoritativa.** Todo estado de gameplay vive em objetos
   de dados (`WorldGrid`, `WorldCell`, `FieldData`, ...), nunca na arvore de
   cenas. Nodes 3D sao apenas apresentacao e interacao.
2. **Separacao rigida de camadas:**
   - Visual Nodes = apresentacao e input
   - Data Objects (`scripts/data/`) = estado do jogo (RefCounted, sem Node)
   - Managers (`scripts/systems/`) = regras e coordenacao (Nodes em `Main.tscn`)
   - Resources (`scripts/resources/` + `.tres` em `data/`) = definicoes de conteudo
3. **Sinais via EventBus.** Sistemas nao se referenciam diretamente; emitem e
   escutam sinais no autoload `EventBus`. Sinais sao adicionados quando o passo
   que os usa e implementado, nunca antes.
4. **Somente 2 autoloads no MVP:** `EventBus` e `GameDB`. Managers vivem dentro
   de `Main.tscn` sob `Systems`. Nao promover managers a autoload.
5. **Conteudo data-driven.** Novo conteudo (cultura, veiculo, predio, estrada,
   item) entra como Resource `.tres`, nao como codigo novo.
6. **Debug visivel primeiro.** Toda feature nova expoe estado no DebugPanel
   (celula, jobs, estados de veiculo/campo) antes de ganhar UI bonita.
7. **Escopo MVP travado.** 1 cultura (trigo), 1 insumo (fertilizante),
   1 veiculo (small_truck), 1 estrada (dirt), 4 predios. Nada alem disso antes
   do Passo 10 fechar.

## Arvore de cena (Main.tscn)

```
GameRoot (Node3D)
├── CameraRig (Node3D) > Camera3D
├── WorldRoot (Node3D) > Ground, FieldRoot, BuildingRoot, VehicleRoot, FXRoot
├── Systems (Node)     > managers (WorldGrid, BuildController, ...)
└── UI (CanvasLayer)   > TopBar, BuildMenu, SelectionPanel, DebugPanel
```

## Convencoes

- Grade: celulas `Vector2i`, origem (0,0) no canto, `cell_size = 2.0` unidades
  de mundo. Grade padrao 64x64. Conversao mundo<->celula centralizada em
  `WorldGrid` — nenhum outro script faz essa conta.
- Ids de conteudo: `StringName` snake_case (`&"wheat"`, `&"small_truck"`).
- Scripts: snake_case; classes com `class_name` PascalCase; scenes PascalCase.
- Sem fisica para picking do mouse: usar interseccao matematica com o plano
  y=0 (`Plane(Vector3.UP, 0)`), mais simples e determinista.
- Pathfinding sera `AStarGrid2D` encapsulado em `PathfindingService` (Passo 7);
  veiculos so andam em celulas `is_road`.
- Nao criar testes automatizados por enquanto; cada passo tem teste manual
  descrito no plano.

## O que NAO fazer

- Nao usar a arvore visual como fonte de verdade.
- Nao adicionar seasons, clima, multiplas culturas/veiculos/estradas, save/load
  ou economia avancada antes do Passo 10.
- Nao refatorar sistemas fora do escopo do passo atual.
