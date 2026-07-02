# MVP Plan: Simulador de Logistica Agricola

Decisoes de arquitetura e guardrails estao em `CLAUDE.md` na raiz. Este arquivo
so tem a sequencia de passos. Leia a secao do passo que o prompt da sessao pedir.

## Passo 0: Fundacao do projeto
Objetivo: projeto Godot 4.x que abre sem erro com a espinha pronta.
Arquivos: estrutura de pastas completa, `Main.tscn` com arvore
`GameRoot > {CameraRig, WorldRoot, Systems, UI}`, autoloads vazios `event_bus.gd`
e `game_db.gd`, materiais placeholder.
Aceite: roda sem erro, arvore montada, autoloads carregam vazios.
Teste manual: abrir, rodar, console limpo.

## Passo 1: Camera top-down
Arquivos: `scripts/systems/camera_rig.gd`.
Comportamento: pan (WASD e drag), zoom com limites, ortho ou FOV baixo.
Aceite: pan e zoom suaves, dentro de limites.
Teste manual: mover e ampliar sem estourar bordas.

## Passo 2: Grade logica e selecao de celula
Arquivos: `scripts/data/world_cell.gd`, `scripts/systems/world_grid.gd`.
Comportamento: raycast no chao vira celula, hover destaca, coordenada no debug.
Aceite: hover destaca a celula certa; coordenada exibida.
Teste manual: passar o mouse e ler a celula no debug.

## Passo 3: Ferramenta de estrada
Arquivos: `scripts/systems/build_controller.gd`, visual sincronizado da grade logica.
Comportamento: click-drag marca `is_road`, demolicao limpa, validacao de buildable.
Aceite: colocar e remover; logico e visual batem.
Teste manual: desenhar uma malha e apagar parte dela.

## Passo 4: Resources e GameDB
Arquivos: `scripts/resources/{item_def,crop_def,vehicle_def,building_def,road_def}.gd`,
`.tres` para fertilizante, trigo, small_truck, os 4 predios, dirt road; `game_db.gd`
carrega tudo e expoe lookup por id.
Aceite: `GameDB.get_crop(&"wheat")` retorna o Resource.
Teste manual: rodar e conferir ids carregados no console.

## Passo 5: Predios e selecao
Arquivos: `scripts/systems/building_manager.gd`, `scripts/data/building_data.gd`,
cenas placeholder dos predios, `SelectionPanel`.
Comportamento: footprint validado, sem sobreposicao, exige estrada adjacente.
Aceite: coloca os 4; sobreposicao e isolamento bloqueados; selecao mostra info.
Teste manual: tentar sobrepor e tentar colocar isolado de estrada.

## Passo 6: Campos
Arquivos: `scripts/systems/field_manager.gd`, `scripts/data/field_data.gd`.
Comportamento: drag de retangulo cria `FieldData` (cells, crop_id, state=empty),
adjacente a estrada.
Aceite: drag cria campo; estado visivel na selecao.
Teste manual: criar campo e ver state "empty".

## Passo 7: Servico de pathfinding
Arquivos: `scripts/systems/pathfinding_service.gd` (encapsula `AStarGrid2D`),
rebuild ao mudar estrada, `find_path(from, to) -> Array[Vector2i]`.
Aceite: acha caminho entre predios conectados; reporta ausencia quando desconectado.
Teste manual: clicar dois predios e ver a linha; cortar a estrada e ver o aviso.

## Passo 8: Veiculo e movimento
Arquivos: `scenes/vehicles/SmallTruck.tscn`, `scripts/systems/vehicle.gd`,
`scripts/systems/vehicle_manager.gd`, `scripts/data/vehicle_data.gd`.
Comportamento: estados Idle/MovingToPickup/Loading/MovingToDropoff/Unloading/
ReturningToDepot. Spawn no Vehicle Depot. Interpola centro a centro.
Aceite: caminhao nasce no depot e percorre um path de debug suavemente.
Teste manual: mandar dirigir um caminho fixo e observar.

## Passo 9: Jobs e logistica
Arquivos: `scripts/data/transport_job.gd`, `scripts/systems/logistics_manager.gd`,
estoque nos predios, sinais no EventBus (`job_created`, `job_assigned`, `job_completed`).
Comportamento: fila de pendentes, atribui ao veiculo idle mais proximo, estoques
atualizam no pickup/dropoff.
Aceite: job manual de fertilizante roda o ciclo completo e conclui.
Teste manual: criar job no debug e acompanhar o lifecycle.

## Passo 10: Fechar o loop da fazenda (entregavel do MVP)
Arquivos: maquina de estados do campo, `scripts/systems/economy_manager.gd`, `TopBar`.
Comportamento: escolher trigo dispara job de fertilizante; ao completar, Growing;
timer leva a ReadyToHarvest; dispara job de colheita e depois job de venda;
EconomyManager credita dinheiro.
Aceite: com os 4 predios, estradas e um campo, o loop roda autonomo e o dinheiro sobe.
Teste manual: montar a fazenda minima, selecionar trigo, nao tocar em nada, ver o
dinheiro subir.

## Passo 11: Passe de legibilidade e satisfacao
Arquivos: FX, SFX, Notifications.
Comportamento: cor do campo por estagio, barras de estoque, icone de carga, linha
de rota, SFX, notificacoes. Upgrade opcional: trocar interpolacao por amostragem
de `Curve3D` sobre os mesmos centros de celula.
Aceite: entende-se o loop sem debug; assistir e agradavel.
Teste manual: QA visual por screenshot.

---

## Pos-MVP (nao construir antes do Passo 10 fechar)
Save/load. Depois: segunda cultura, segundo insumo, segundo veiculo, segunda
estrada, predio de processamento, logistica avancada.
