# Steal an Egg — Roblox Game

Jogo estilo "Steal an Egg" (roubar ovos, chocar pets, gerar renda e roubar de outros jogadores).

## Como usar
1. Abra o Roblox Studio e crie um novo lugar (Baseplate).
2. Crie as pastas conforme indicado abaixo e cole cada script.
3. Adicione RemoteEvents/RemoteFunctions no ReplicatedStorage (listados em cada script).
4. Configure SpawnLocations e Bases no Workspace.

## Estrutura sugerida
- ServerScriptService/
  - GameManager.lua
  - EggSpawner.lua
  - BaseManager.lua
- ReplicatedStorage/
  - RemoteEvents: HatchEgg, StealEgg, UpdateMoney, EggStolen
  - RemoteFunction: GetPlayerData
- StarterPlayer/StarterPlayerScripts/
  - ClientController.lua
- StarterGui/
  - MainHUD (ScreenGui) com frames

## Scripts abaixo (copie cada um para o arquivo correspondente)
