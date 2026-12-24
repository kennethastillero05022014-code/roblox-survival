# Roblox Survival

A playable Roblox survival game foundation with a lobby, configurable server places, gathering, crafting, and combat.

## Included

- Lobby floor, spawn pad, and server selection pads.
- Survival and Hardcore server destinations with return-to-lobby pads.
- Wood, stone, and food gathering nodes.
- Crafting for an Axe, Pickaxe, and Healing Meal.
- Server-authoritative health, hunger, inventory, and tool state.
- Enemies that chase and attack players, with player attacks and respawns.
- A simple HUD with stat bars, inventory, notifications, and crafting buttons.
- Rojo project configuration.

## Setup

1. Create a Lobby place and one place for each server in `src/ReplicatedStorage/Shared/GameConfig.lua`.
2. Set `LobbyPlaceId` and each server's `PlaceId` to the Roblox place IDs.
3. Install [Rojo](https://rojo.io/) and sync `default.project.json` to each place.
4. Start Studio. The lobby script builds `Workspace.SurvivalLobby`; each server script builds its own environment, resources, and enemies.

## How to play

- Hold a gathering prompt near trees, rocks, or bushes to collect resources.
- Use the crafting buttons on the left side of the screen.
- Hold an enemy's attack prompt to fight back.
- Eat a crafted Healing Meal to restore health and hunger.
- Use the return pad to teleport back to the lobby.

## Project structure

- `src/ReplicatedStorage/Shared/GameConfig.lua`: place IDs and server list.
- `src/ReplicatedStorage/Shared/SurvivalConfig.lua`: gameplay balance and recipes.
- `src/ServerScriptService/Survival/ServerManager.lua`: validated teleportation and cooldowns.
- `src/ServerScriptService/Survival/EnvironmentBuilder.lua`: idempotent environment creation.
- `src/ServerScriptService/Survival/PlayerStats.lua`: server-authoritative player state.
- `src/ServerScriptService/Survival/SurvivalGame.server.lua`: gathering, crafting, stats, and enemies.
- `src/ServerScriptService/Survival/Lobby.server.lua`: lobby setup.
- `src/ServerScriptService/Survival/Server.server.lua`: server setup and return pads.
- `src/StarterPlayer/StarterCharacterScripts/SurvivalUI.client.lua`: HUD and crafting interface.

## Verification

JSON project validation and source checks are run locally. Roblox Studio runtime testing requires the place IDs and Rojo sync above.
